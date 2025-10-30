import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:hire_iq/constants/ai_config.dart';
import 'package:hire_iq/models/analysis_report.dart' show AnalysisReport;
import 'package:hire_iq/providers/user_usage_provider.dart';
import 'package:hire_iq/services/ai/chat_models/groq_chat_model.dart';
import 'package:hire_iq/services/ai/ai_http_service.dart';
import 'package:hire_iq/services/api_client.dart';
import 'package:hire_iq/services/user_usage_service.dart';
import 'package:langchain/langchain.dart';
import 'package:langchain_openai/langchain_openai.dart';

class AiService {
  final _userUsageService = UserUsageService();
  final _aiHttpService = AiHttpService();
  final dio = ApiClient().dio;

  ChatOpenAI initChatModel() {
    final model = GroqChatModel();
    return model.chatInstance;
  }

  Future<String> ask({required String message}) async {
    return await _aiHttpService.ask(message);
  }

  Future<String> generateJobDescription(String jobTitle, WidgetRef ref) async {
    ref.invalidate(userUsageProvider);
    final usage = await ref.read(userUsageProvider.future);
    handleDailyLimitReached(usage);
    String prompt =
        """
You are an expert in writing professional job descriptions that follow common patterns used in well-written job offer posts.

Given the following job title: $jobTitle

The text should be between 700 and 1,980 characters.

Output only the job description as clean, plain text—do not include any explanation, notes, headings, or formatting; only the description itself.
""";
    return await ask(message: prompt);
  }

  Future<AnalysisReport> provideResumeAnalysisReport({
    required String resumeText,
    required String jobTitle,
    required String jobDescription,
    required String userId,
    String? lang = 'english',
    required WidgetRef ref,
  }) async {
    try {
      ref.invalidate(userUsageProvider);
      final usage = await ref.read(userUsageProvider.future);
      handleDailyLimitReached(usage);

      AnalysisReport? formattedResponse;
      int delayMs = 500;
      int maxAttempts = 3;
      while (maxAttempts > 0 && formattedResponse == null) {
        formattedResponse = await _aiHttpService.provideResumeAnalysisReport(
          resumeText: resumeText,
          jobTitle: jobTitle,
          jobDescription: jobDescription,
          lang: lang
        );
        maxAttempts--;
        if (formattedResponse == null && maxAttempts > 0) {
          await Future.delayed(Duration(milliseconds: delayMs));
          delayMs *= 2;
        }
      }
      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userId);
      await _userUsageService.incrementAnalyses(userRef);

      return formattedResponse!;
    } catch (e) {
      debugPrint("Error while analyzing resume : $e");
      rethrow;
    }
  }
}
