import 'package:http/http.dart' as http;
import 'package:html/parser.dart';

void main() async {
  final groups = [
    '1_1', '1_2', '2_1', '2_2', '3_1', '3_2',
    '4_1', '4_2', '5_1', '5_2', '6_1', '6_2'
  ];

  for (final group in groups) {
    print('Testing channel dp_dtek_$group');
    final channelUrl = 'https://t.me/s/dp_dtek_$group';
    try {
      final response = await http.get(Uri.parse(channelUrl));
      if (response.statusCode != 200) {
        print(' Failed: HTTP ${response.statusCode}');
        continue;
      }
      final document = parse(response.body);
      final messages = document.querySelectorAll('.tgme_widget_message_text');
      if (messages.isEmpty) {
        print(' Failed: No messages found');
      } else {
        print(' Success: Found ${messages.length} messages');
      }
    } catch (e) {
      print(' Error: $e');
    }
  }
}
