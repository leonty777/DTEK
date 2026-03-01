import 'dart:io';

void main() async {
  try {
    final src = File(r'C:\Users\leonty\.gemini\antigravity\brain\e8fa5e08-48a4-41ba-b2ea-08665d56e600\app_icon_1772274524174.png');
    final dst = File(r'c:\Users\leonty\Desktop\32\dtek_3_2\assets\app_icon.png');
    
    if (await src.exists()) {
      await src.copy(dst.path);
      print('Copied successfully');
    } else {
      print('Source does not exist');
    }
  } catch (e) {
    print('Failed: $e');
  }
}
