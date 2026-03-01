import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart';
import '../models/schedule_entry.dart';
import '../theme/app_theme.dart';

class PowerStatus {
  final bool hasPower;
  final Duration? remainingTime;
  final String? nextState;
  final String? nextStateTimeRange;

  PowerStatus({
    required this.hasPower,
    this.remainingTime,
    this.nextState,
    this.nextStateTimeRange,
  });
}

class TelegramParserService {
  static const String channelUrl = 'https://t.me/s/dp_dtek_3_1';

  Future<Map<String, dynamic>> fetchLatestData() async {
    try {
      final response = await http.get(Uri.parse(channelUrl));
      if (response.statusCode != 200) {
        throw Exception('Failed to load telegram channel');
      }

      final document = parse(response.body);
      final messages = document.querySelectorAll('.tgme_widget_message_text');

      if (messages.isEmpty) {
        throw Exception('No messages found in the channel');
      }

      List<ScheduleEntry> bestSchedule = [];
      PowerStatus? latestStatus;

      final now = DateTime.now();
      final todayStr = "${now.day.toString().padLeft(2, '0')}.${now.month.toString().padLeft(2, '0')}.${now.year}";
      
      // Регулярное выражение для поиска времени
      final timeRegex = RegExp(r'(\d{1,2}:\d{2})\s*-\s*(\d{1,2}:\d{2})');

      // Идем от новых к старым
      for (var i = messages.length - 1; i >= 0; i--) {
        final text = messages[i].text;
        final html = messages[i].innerHtml;

        // 1. Поиск текущего статуса (💡/🕯)
        if (latestStatus == null) {
          final lowerText = text.toLowerCase();
          if (lowerText.contains('💡') || lowerText.contains('🕯') || 
              lowerText.contains('світло є') || lowerText.contains('свет есть') ||
              lowerText.contains('немає світла') || lowerText.contains('света нет')) {
            
            // Пропускаем сводки с кучей иконок
            if ('💡'.allMatches(text).length + '🕯'.allMatches(text).length < 3) {
              latestStatus = _parseCurrentStatus(text);
            }
          }
        }

        // 2. Поиск графика (логика из рабочего проекта)
        // Если сообщение содержит сегодняшнюю дату
        if (text.contains(todayStr) || text.contains('сьогодні') || text.contains('Сьогодні')) {
          // Разрезаем на блоки по календарям или предупреждениям
          final dayBlocks = html.split(RegExp(r'(🗓|⚠️)'));
          
          // Ищем блок, где есть сегодняшняя дата (или он единственный)
          String? todayBlockHtml = dayBlocks.firstWhere(
            (block) => block.contains(todayStr) || block.contains('сьогодні') || block.contains('Сьогодні'),
            orElse: () => dayBlocks.length == 1 ? dayBlocks.first : '',
          );

          if (todayBlockHtml.isNotEmpty) {
            final lines = todayBlockHtml.split(RegExp(r'<br/?>'));
            List<ScheduleEntry> foundEntries = [];

            for (var line in lines) {
              final cleanLine = parse(line).body?.text ?? '';
              
              if (cleanLine.contains('⭕') || cleanLine.contains('🔴') || 
                  cleanLine.contains('🟥') || cleanLine.contains('❌') ||
                  cleanLine.contains('🟡') || cleanLine.contains('🟨') || 
                  cleanLine.contains('🟢') || cleanLine.contains('🟩') || 
                  cleanLine.contains('✅')) {
                
                final match = timeRegex.firstMatch(cleanLine);
                if (match != null) {
                  final start = match.group(1)!;
                  final end = match.group(2)!;
                  
                  bool isOff = cleanLine.contains('⭕') || cleanLine.contains('🔴') || 
                               cleanLine.contains('🟥') || cleanLine.contains('❌');
                  bool isPossible = cleanLine.contains('🟡') || cleanLine.contains('🟨');
                  
                  String status = 'Available';
                  Color color = AppTheme.statusGreen;
                  
                  if (isOff) {
                    status = 'Outage';
                    color = AppTheme.statusRed;
                  } else if (isPossible) {
                    status = 'Possible Outage';
                    color = AppTheme.orangeAccent;
                  }
                  
                  foundEntries.add(ScheduleEntry(
                    startTime: _parseTime(start),
                    endTime: _parseTime(end),
                    status: status,
                    statusColor: color,
                  ));
                }
              }
            }

            if (foundEntries.isNotEmpty) {
              bestSchedule = foundEntries;
              // Если нашли и статус и график - выходим
              if (latestStatus != null) break;
            }
          }
        }
      }

      return {
        'schedule': bestSchedule,
        'status': latestStatus,
      };
    } catch (e) {
      debugPrint('Error parsing telegram: $e');
      rethrow;
    }
  }

  PowerStatus _parseCurrentStatus(String text) {
    final lowerText = text.toLowerCase();
    final lightPos = text.indexOf('💡');
    final candlePos = text.indexOf('🕯');
    
    bool hasPower = false;
    if (lightPos != -1 && (candlePos == -1 || lightPos < candlePos)) {
      hasPower = true;
    } else if (candlePos != -1) {
      hasPower = false;
    } else if (lowerText.contains('світло є') || lowerText.contains('свет есть')) {
      hasPower = true;
    } else if (lowerText.contains('немає світла') || lowerText.contains('света нет')) {
      hasPower = false;
    } else {
      hasPower = text.contains('💡') || text.contains('\u{1F4A1}');
    }
    
    Duration? remaining;
    // Поддержка "5 год." или "5 год" или "5год"
    final timeMatch = RegExp(r'(\d+)\s*(год|ч)\s*(\d+)?\s*(хв|м)?').firstMatch(text);
    if (timeMatch != null) {
      final hours = int.parse(timeMatch.group(1)!);
      final minutesStr = timeMatch.group(3);
      final minutes = minutesStr != null ? int.parse(minutesStr) : 0;
      remaining = Duration(hours: hours, minutes: minutes);
    }

    String? nextState;
    if (text.contains('відключення') || text.contains('отключение') || text.contains('Наступна черга')) {
      nextState = 'Outage';
    } else if (text.contains('включення') || text.contains('включение') || text.contains('світло буде')) {
      nextState = 'Available';
    }

    String? range;
    final rangeMatch = RegExp(r'(\d{2}:\d{2})\s*-\s*(\d{2}:\d{2})').firstMatch(text);
    if (rangeMatch != null) {
      range = rangeMatch.group(0);
    }

    return PowerStatus(
      hasPower: hasPower,
      remainingTime: remaining,
      nextState: nextState,
      nextStateTimeRange: range,
    );
  }

  TimeOfDay _parseTime(String timeStr) {
    final parts = timeStr.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }
}
