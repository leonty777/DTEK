import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/schedule_entry.dart';
import '../services/telegram_parser_service.dart';

class PowerData {
  final List<ScheduleEntry> schedule;
  final PowerStatus? status;
  final DateTime lastUpdated;

  PowerData({required this.schedule, this.status, required this.lastUpdated});
}

final telegramParserServiceProvider = Provider((ref) => TelegramParserService());

final powerDataProvider = FutureProvider<PowerData>((ref) async {
  final service = ref.watch(telegramParserServiceProvider);
  
  // Авто-обновление каждые 7 минут
  final timer = Timer.periodic(const Duration(minutes: 7), (timer) {
    ref.invalidateSelf();
  });

  // Очистка таймера при уничтожении провайдера
  ref.onDispose(() => timer.cancel());

  final data = await service.fetchLatestData();
  
  return PowerData(
    schedule: data['schedule'] as List<ScheduleEntry>,
    status: data['status'] as PowerStatus?,
    lastUpdated: DateTime.now(),
  );
});
