import 'dart:io';

void main() {
  final file = File('build/app/outputs/flutter-apk/app-release.apk');
  if (file.existsSync()) {
    final stat = file.statSync();
    print('APK modified time: ${stat.modified}');
  } else {
    print('APK not found');
  }
}
