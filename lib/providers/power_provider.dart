import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/schedule_entry.dart';
import '../services/telegram_parser_service.dart';

import 'group_provider.dart';

class PowerData {
  final List<ScheduleEntry> schedule;
  final PowerStatus? status;
  final DateTime lastUpdated;

  PowerData({required this.schedule, this.status, required this.lastUpdated});
}

final telegramParserServiceProvider = Provider((ref) => TelegramParserService());

final powerDataProvider = FutureProvider<PowerData>((ref) async {
  final service = ref.watch(telegramParserServiceProvider);
  final groupState = ref.watch(groupProvider);
  
  if (groupState.isLoading) {
    // Return empty state or throw while loading prefs, 
    // but better to just return empty until loaded if it's quick
    return PowerData(schedule: [], status: null, lastUpdated: DateTime.now());
  }

  // Авто-обновление каждые 7 минут
  final timer = Timer.periodic(const Duration(minutes: 7), (timer) {
    ref.invalidateSelf();
  });

  // Очистка таймера при уничтожении провайдера
  ref.onDispose(() => timer.cancel());

  final data = await service.fetchLatestData(groupState.groupUrl);

  
  return PowerData(
    schedule: data['schedule'] as List<ScheduleEntry>,
    status: data['status'] as PowerStatus?,
    lastUpdated: DateTime.now(),
  );
});
