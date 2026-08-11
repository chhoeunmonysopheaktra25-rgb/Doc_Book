import 'dart:io';
import 'package:http/http.dart' as http;

class TelegramService {
  // 🔗 ដាក់ Telegram Bot Token និង Chat ID របស់អ្នកនៅទីនេះ
  static const String botToken = '8993734864:AAGGVyPSQ-RJ5nEv2xmaLUIvfM8EwyJcRq4';
  static const String chatId = '7100541485';

  // 1. ផ្ញើសារអក្សរ (Text)
  static Future<bool> sendMessage(String text) async {
    try {
      final url = Uri.parse('https://api.telegram.org/bot$botToken/sendMessage');
      final response = await http.post(
        url,
        body: {
          'chat_id': chatId,
          'text': text,
        },
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // 2. ផ្ញើរូបភាព (Photo)
  static Future<bool> sendPhoto(File file) async {
    try {
      final url = Uri.parse('https://api.telegram.org/bot$botToken/sendPhoto');
      var request = http.MultipartRequest('POST', url)
        ..fields['chat_id'] = chatId
        ..files.add(await http.MultipartFile.fromPath('photo', file.path));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // 3. ផ្ញើឯកសារ (Document / PDF)
  static Future<bool> sendDocument(File file) async {
    try {
      final url = Uri.parse('https://api.telegram.org/bot$botToken/sendDocument');
      var request = http.MultipartRequest('POST', url)
        ..fields['chat_id'] = chatId
        ..files.add(await http.MultipartFile.fromPath('document', file.path));

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}