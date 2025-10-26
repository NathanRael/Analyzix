import 'package:hire_iq/constants/ai_config.dart';
import 'package:hire_iq/services/ai/chat_models/chat_model.dart';
import 'package:langchain_openai/langchain_openai.dart';
import 'package:langchain_openai/src/chat_models/chat_openai.dart';

class OllamaChatModel implements ChatModel {
  ChatOpenAI chatInstance;

  OllamaChatModel()
    : chatInstance = ChatOpenAI(
        apiKey: aiConfig.apiKey.ollama,
        baseUrl: aiConfig.baseUrl.ollama,
        defaultOptions: ChatOpenAIOptions(temperature: 0.5, model: "llama3.2"),
      );

  @override
  ChatOpenAI getInstance() {
    return chatInstance;
  }
}
