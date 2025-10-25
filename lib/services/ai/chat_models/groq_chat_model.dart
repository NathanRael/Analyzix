import 'package:hire_iq/constants/ai_config.dart' show aiConfig;
import 'package:hire_iq/services/ai/chat_models/chat_model.dart';
import 'package:langchain_openai/langchain_openai.dart' show ChatOpenAIOptions;
import 'package:langchain_openai/src/chat_models/chat_openai.dart';

class GroqChatModel implements ChatModel {
  final ChatOpenAI chatInstance;

  GroqChatModel()
    : chatInstance = ChatOpenAI(
        apiKey: aiConfig.apiKey.groq,
        baseUrl: aiConfig.baseUrl.groq,
        defaultOptions: ChatOpenAIOptions(
          temperature: 0.5,
          model: aiConfig.models.groq.llama_3_1_8b_instant,
        ),
      );

  @override
  ChatOpenAI getInstance() {
    return chatInstance;
  }
}
