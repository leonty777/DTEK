import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';
import '../theme/app_theme.dart';
import '../widgets/status_circle.dart';
import '../widgets/countdown_timer.dart';
import '../widgets/schedule_list.dart';
import '../providers/power_provider.dart';
import '../providers/group_provider.dart';
import '../models/schedule_entry.dart';
import '../services/desktop_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool isWidgetMode = false;

  Future<void> switchToWidget() async {
    setState(() => isWidgetMode = true);
    await windowManager.setAsFrameless();
    await windowManager.setHasShadow(false);
    await windowManager.setMaximizable(false);
    await windowManager.setMinimumSize(const Size(220, 130));
    await windowManager.setSize(const Size(220, 130));
    await windowManager.setAlwaysOnBottom(true);
  }

  Future<void> switchToNormal() async {
    await windowManager.setMinimumSize(const Size(400, 700));
    await windowManager.setTitleBarStyle(TitleBarStyle.normal);
    await windowManager.setHasShadow(true);
    await windowManager.setMaximizable(true);
    if (await windowManager.isMaximized()) {
      await windowManager.unmaximize();
    }
    await windowManager.setSize(const Size(400, 700));
    // Center it somewhat, normal window logic would handle its position typically.
    await windowManager.setAlwaysOnBottom(false);
    
    // Switch state after setting window properties
    setState(() => isWidgetMode = false);
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final powerDataAsync = ref.watch(powerDataProvider);
    final groupState = ref.watch(groupProvider);

    return powerDataAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, stack) => Scaffold(
        body: Center(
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
                if (isWidgetMode) ...[
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: switchToNormal,
                    child: const Text('Развернуть'),
                  )
                ]
              ],
            ),
          ),
        ),
      ),
      data: (data) {
        final now = TimeOfDay.now();
        final nowMinutes = now.hour * 60 + now.minute;
        
        ScheduleEntry? activeEntry;
        for (var entry in data.schedule) {
          final start = entry.startTime.hour * 60 + entry.startTime.minute;
          var end = entry.endTime.hour * 60 + entry.endTime.minute;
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

        WidgetsBinding.instance.addPostFrameCallback((_) {
          DesktopService.updateTrayStatus(hasPower, statusText);
        });

        if (isWidgetMode) {
          return Scaffold(
            backgroundColor: Colors.transparent,
            body: GestureDetector(
              onPanStart: (details) {
                windowManager.startDragging();
              },
              onDoubleTap: switchToNormal,
              child: Container(
                  width: double.infinity,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: hasPower ? AppTheme.statusGreen : AppTheme.statusRed,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white24, width: 2),
                    boxShadow: [
                      BoxShadow(color: Colors.black.withOpacity(0.5), blurRadius: 10)
                    ]
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        statusText,
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      if (timeUntilChange != null)
                        WidgetSimpleTimer(remaining: timeUntilChange, nextState: nextStateLabel),
                      const SizedBox(height: 4),
                      Text(
                        'Двойной клик чтобы вернуть окнo',
                        style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.6)),
                      )
                    ],
                  ),
                ),
              ),
            );
        }

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Группа: ', style: TextStyle(fontSize: 18)),
                DropdownButton<String>(
                  value: groupState.selectedGroup,
                  dropdownColor: AppTheme.surfaceColor,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  underline: const SizedBox(),
                  icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                  items: availableGroups.map((String group) {
                    return DropdownMenuItem<String>(
                      value: group,
                      child: Text(group),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      ref.read(groupProvider.notifier).setGroup(newValue);
                    }
                  },
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () => ref.refresh(powerDataProvider),
              ),
            ],
          ),
          body: RefreshIndicator(
            onRefresh: () async => ref.refresh(powerDataProvider),
            child: SingleChildScrollView(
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
                  const SizedBox(height: 40),
                  if (data.schedule.isNotEmpty)
                    ScheduleList(schedule: data.schedule),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class WidgetSimpleTimer extends StatefulWidget {
  final Duration remaining;
  final String nextState;
  const WidgetSimpleTimer({super.key, required this.remaining, required this.nextState});

  @override
  State<WidgetSimpleTimer> createState() => _WidgetSimpleTimerState();
}

class _WidgetSimpleTimerState extends State<WidgetSimpleTimer> {
  late Duration _remainingTime;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remainingTime = widget.remaining;
    _startTimer();
  }

  @override
  void didUpdateWidget(WidgetSimpleTimer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.remaining != oldWidget.remaining) {
      setState(() {
        _remainingTime = widget.remaining;
      });
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remainingTime.inSeconds > 0) {
        setState(() => _remainingTime -= const Duration(seconds: 1));
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _formatDuration(Duration duration) {
    if (duration.isNegative) return "00:00:00";
    String twoDigits(int n) => n.toString().padLeft(2, "0");
    String hours = twoDigits(duration.inHours);
    String minutes = twoDigits(duration.inMinutes.remainder(60));
    String seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$hours:$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          "до ${widget.nextState}:",
          style: const TextStyle(fontSize: 12, color: Colors.white70),
        ),
        Text(
          _formatDuration(_remainingTime),
          style: const TextStyle(
            fontSize: 24,
            fontFamily: 'monospace',
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
