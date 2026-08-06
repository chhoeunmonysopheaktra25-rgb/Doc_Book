import 'package:get/get.dart';
import 'package:google_generative_ai/google_generative_ai.dart';


class ChatMessage {
  final String text;
  final bool isUser;
  ChatMessage({required this.text, required this.isUser});
}

class ChatBotController extends GetxController {
  var messages = <ChatMessage>[].obs;
  var isLoading = false.obs;

  late GenerativeModel _model;

  // ⚠️ ដាក់ API Key របស់អ្នកដែលបាន Copy ពី Google AI Studio នៅទីនេះ
 final String _apiKey = 'AQ.Ab8RN6KefgYcKoIxxRE9cBrx3gWOXz0GujRoyIKgBJwRk6uprg.env'; 

  @override
  void onInit() {
    super.onInit();
    
    // បង្កើត Gemini Model ជាមួយ System Instruction សម្រាប់ Doctor Assistant
    _model = GenerativeModel(
      model: 'gemini-1.5-flash',
     apiKey: _apiKey,
      systemInstruction: Content.system(
        'អ្នកគឺជាជំនួយការ AI វេជ្ជសាស្ត្រក្នុងកម្មវិធី DocBook។ '
        'តួនាទីរបស់អ្នកគឺផ្តល់ប្រឹក្សាសុខភាពបឋមដោយសុភាពរាបសារ។ '
        'ត្រូវរំលឹកអ្នកជំងឺជានិច្ចថា ចម្លើយរបស់អ្នកមិនជំនួសការវិនិច្ឆ័យពីគ្រូពេទ្យផ្ទាល់នោះទេ។',
      ),
    );

    // សារស្វាគមន៍ដំបូង
    messages.add(
      ChatMessage(
        text: 'ជម្រាបសួរ! ខ្ញុំជាជំនួយការ AI របស់ DocBook 🤖\n'
              'ខ្ញុំអាចជួយផ្តល់ប្រឹក្សាសុខភាពបឋម និងឆ្លើយសំណួរសាមញ្ញៗបាន។\n\n'
              '⚠️ បញ្ជាក់៖ ចម្លើយរបស់ AI មិនមែនជាការវិនិច្ឆ័យផ្លូវការពីគ្រូពេទ្យឡើយ។',
        isUser: false,
      ),
    );
  }

  Future<void> sendMessage(String userPrompt) async {
    if (userPrompt.trim().isEmpty) return;

    // បន្ថែមសាររបស់ User ទៅក្នុង Chat
    messages.add(ChatMessage(text: userPrompt, isUser: true));
    isLoading.value = true;

    try {
      // Request ទៅ Gemini API ភ្លាមៗ (Real-time)
      final response = await _model.generateContent([Content.text(userPrompt)]);
      
      final botReply = response.text ?? 'សុំទោស ខ្ញុំមិនអាចឆ្លើយសំណួរនេះបានទេ។';
      messages.add(ChatMessage(text: botReply, isUser: false));
    } catch (e) {
      messages.add(
        ChatMessage(
          text: 'មានបញ្ហាក្នុងការតភ្ជាប់ សូមពិនិត្យមើល API Key ឬអ៊ីនធឺណិតរបស់អ្នក។',
          isUser: false,
        ),
      );
    } finally {
      isLoading.value = false;
    }
  }
}