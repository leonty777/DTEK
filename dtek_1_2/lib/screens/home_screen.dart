import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import '../widgets/status_circle.dart';
import '../widgets/countdown_timer.dart';
import '../widgets/schedule_list.dart';
import '../providers/power_provider.dart';
import '../models/schedule_entry.dart';
import '../services/desktop_service.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final powerDataAsync = ref.watch(powerDataProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('DTEK 1.2 Power Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => ref.refresh(powerDataProvider),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.refresh(powerDataProvider),
        child: powerDataAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (err, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   const Icon(Icons.error_outline, size: 60, color: AppTheme.statusRed),
                  const SizedBox(height: 16),
                  const Text(
                    'Не удалось загрузить данные. Проверь интернет или Telegram канал.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => ref.refresh(powerDataProvider),
                    child: const Text('Повторить'),
                  ),
                ],
              ),
            ),
          ),
          data: (data) {
            // ЛОГИКА РАСЧЕТА СТАТУСА НА ОСНОВЕ ГРАФИКА (как в dtek)
            final now = TimeOfDay.now();
            final nowMinutes = now.hour * 60 + now.minute;
            
            ScheduleEntry? activeEntry;
            for (var entry in data.schedule) {
              final start = entry.startTime.hour * 60 + entry.startTime.minute;
              var end = entry.endTime.hour * 60 + entry.endTime.minute;
              
              // Обработка перехода через полночь (00:00 в конце интервала)
              if (end == 0) end = 24 * 60;

              if (nowMinutes >= start && nowMinutes < end) {
                activeEntry = entry;
                break;
              }
            }

            bool hasPower = activeEntry?.status == 'Available';
            bool isPossible = activeEntry?.status == 'Possible Outage';
            
            String statusText = "";
            if (activeEntry != null) {
              if (activeEntry.status == 'Available') statusText = 'Свет ЕСТЬ';
              else if (activeEntry.status == 'Outage') statusText = 'Света НЕТ';
              else if (activeEntry.status == 'Possible Outage') statusText = 'ВОЗМОЖНО отключение';
            } else if (data.status != null) {
              statusText = data.status!.hasPower ? 'Свет ЕСТЬ' : 'Света НЕТ';
              hasPower = data.status!.hasPower;
            }

            Duration? timeUntilChange;
            String nextStateLabel = "";

            if (activeEntry != null) {
              var end = activeEntry.endTime.hour * 60 + activeEntry.endTime.minute;
              if (end == 0) end = 24 * 60;
              timeUntilChange = Duration(minutes: end - nowMinutes);
              nextStateLabel = hasPower ? "отключения" : "включения";
            }

            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Text(
                    'Обновлено: ${_formatDateTime(data.lastUpdated)}',
                    style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 12),
                  ),
                  const SizedBox(height: 18),
                  StatusCircle(
                    hasPower: hasPower,
                    isPossible: isPossible,
                    statusText: statusText,
                  ),
                  const SizedBox(height: 40),
                  if (timeUntilChange != null)
                    CountdownTimer(
                      initialRemainingTime: timeUntilChange,
                      nextState: nextStateLabel,
                    ),
                  Builder(builder: (context) {
                    // Update tray and notify on status change
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      DesktopService.updateTrayStatus(hasPower, statusText);
                    });
                    return const SizedBox.shrink();
                  }),
                  const SizedBox(height: 40),
                  if (data.schedule.isNotEmpty)
                    ScheduleList(schedule: data.schedule),
                  const SizedBox(height: 30),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';
  }
}
