import 'dart:io';
import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';
import 'package:system_tray/system_tray.dart';
import 'package:local_notifier/local_notifier.dart';

class DesktopService {
  static final SystemTray _systemTray = SystemTray();
  static final AppWindow _appWindow = AppWindow();
  static String? _lastStatus;

  static Future<void> init() async {
    try {
      if (!Platform.isWindows && !Platform.isLinux && !Platform.isMacOS) return;

      await windowManager.ensureInitialized();

      WindowOptions windowOptions = const WindowOptions(
        size: Size(400, 700),
        center: true,
        backgroundColor: Colors.white, // Изменили с transparent на white
        skipTaskbar: false,
        titleBarStyle: TitleBarStyle.normal,
        title: 'DTEK 3.2 Tracker',
      );
      
      await windowManager.waitUntilReadyToShow(windowOptions, () async {
        await windowManager.show();
        await windowManager.focus();
      });

      // Инициализируем трей отдельно и не блокируем поток
      initSystemTray().catchError((e) => debugPrint("Tray init error: $e"));
    } catch (e) {
      debugPrint("Desktop init error: $e");
    }
  }

  static Future<void> initSystemTray() async {
    try {
      String iconPath = 'assets/app_icon.png';

      final Menu menu = Menu();
      await menu.buildFrom([
        MenuItemLabel(label: 'Show', onClicked: (menuItem) => _appWindow.show()),
        MenuItemLabel(label: 'Hide', onClicked: (menuItem) => _appWindow.hide()),
        MenuSeparator(),
        MenuItemLabel(label: 'Exit', onClicked: (menuItem) => exit(0)),
      ]);

      await _systemTray.initSystemTray(
        title: "DTEK 3.2",
        iconPath: iconPath,
      );
      await _systemTray.setContextMenu(menu);

      _systemTray.registerSystemTrayEventHandler((eventName) {
        if (eventName == kSystemTrayEventClick) {
          Platform.isWindows ? _appWindow.show() : _systemTray.popUpContextMenu();
        } else if (eventName == kSystemTrayEventRightClick) {
          Platform.isWindows ? _systemTray.popUpContextMenu() : _appWindow.show();
        }
      });
    } catch (e) {
      debugPrint("System tray error: $e");
    }
  }

  static Future<void> updateTrayStatus(bool hasPower, String status) async {
    if (!Platform.isWindows) return;
    
    try {
      await _systemTray.setToolTip("DTEK 3.2: $status");

      if (_lastStatus != status) {
        if (_lastStatus != null) {
          showNotification(status);
        }
        _lastStatus = status;
      }
    } catch (e) {
      debugPrint("Update tray error: $e");
    }
  }

  static void showNotification(String status) {
    try {
      LocalNotification notification = LocalNotification(
        title: "Статус электроэнергии",
        body: status,
        silent: false,
      );
      notification.show();
    } catch (e) {
      debugPrint("Notification error: $e");
    }
  }
}
