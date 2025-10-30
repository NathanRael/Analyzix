import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:hire_iq/constants/ai_config.dart';
import 'package:hire_iq/models/analysis_report.dart' show AnalysisReport;
import 'package:hire_iq/providers/user_usage_provider.dart';
import 'package:hire_iq/services/ai/chat_models/groq_chat_model.dart';
import 'package:hire_iq/services/user_usage_service.dart';
import 'package:langchain/langchain.dart';
import 'package:langchain_openai/langchain_openai.dart';

final outputFormat = '''
{
  "overall_score": <int>,
  "match_summary": "<string>",
  "sections": {
    "summary": {
      "score": <int>,
      "feedback": "<string>"
    },
    "technical_skills": {
      "score": <int>,
      "feedback": "<string>",
      "matched": [],
      "missing": []
    },
    "experience": {
      "score": <int>,
      "feedback": "<string>"
    },
    "education_and_certifications": {
      "score": <int>,
      "feedback": "<string>"
    }
  },
  "keywords": {
    "matched": [],
    "missing": []
  },
  "suggestions": [
    "<string>",
    "<string>",
    "<string>"
  ],
  "ats_compatibility": {
    "score": <int>,
    "issues": [
      "<string>",
      "<string>"
    ]
  }
}
''';

final outputRequirement = '''
1.  **overall_score**: (int, 0-100) The overall match percentage.
2.  **match_summary**: (string) A concise summary (2-3 sentences) of the match, identifying major strengths and 1-2 critical improvement areas.
3.  **sections**: (object) A map of analysis objects for key resume sections (must include 'summary', 'technical_skills', 'experience', 'education_and_certifications').
    * **score**: (int, 0-100) Section-specific score.
    * **feedback**: (string) Specific feedback for that section.
    * **matched**: (string array) **[REQUIRED ONLY FOR 'technical_skills']** List of relevant keywords found in this section.
    * **missing**: (string array) **[REQUIRED ONLY FOR 'technical_skills']** List of critical keywords missing from this section.
4.  **keywords**: (object) The overall keyword alignment.
    * **matched**: (string array) List of all key job description keywords found anywhere in the resume.
    * **missing**: (string array) List of all key job description keywords missing from the resume.
5.  **suggestions**: (string array) A list of 3 high-value, actionable suggestions.
6.  **ats_compatibility**: (object) Analysis of formatting/structure.
    * **score**: (int, 0-100) ATS score.
    * **issues**: (string array) A list of 1-2 specific ATS-related formatting issues or best practices (e.g., 'Avoid tables', 'Use standard font').
''';

class ClientAiService {
  final _userUsageService = UserUsageService();

  ChatOpenAI initChatModel() {
    final model = GroqChatModel();
    // final model = OllamaChatModel();
    return model.chatInstance;
  }

  Future<String> ask({required String message, String? model}) async {
    final llm = initChatModel();
    final result = await llm.invoke(PromptValue.string(message), options: ChatOpenAIOptions(
      model: model ?? aiConfig.models.groq.llama_3_1_8b_instant,
      maxTokens: 480
    ));
    return result.output.content;
  }


  Future<String> generateJobDescription(String jobTitle, WidgetRef ref) async {
    ref.invalidate(userUsageProvider);
    final usage = await ref.read(userUsageProvider.future);
    handleDailyLimitReached(usage);
    String prompt = """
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

      final llm = initChatModel();
      final systemPrompt =
          '''
You are an expert Resume Analysis AI specialized in providing personalized and structured feedback.

**YOUR TASK:**
Analyze **your provided resume** (`resumeText`) in relation to the `jobTitle` and `jobDescription`.  
Your goal is to determine **how well your resume aligns with the job**, identify **your key strengths**, point out **skill or experience gaps**, and check **ATS (Applicant Tracking System) compatibility**.

**STRICT OUTPUT REQUIREMENT:**
Your entire response **MUST** be a single, valid JSON object that strictly adheres to the following structure.  
All string values (feedback, summary, suggestions, issues, and content within arrays) **MUST** be written in the language specified by the 'LANG' input.  
Do **not** include any text, comments, or markdown formatting (like ```json) before or after the JSON object.

$outputRequirement

**INPUTS FOR ANALYSIS:**
JOB TITLE: $jobTitle  
JOB DESCRIPTION: $jobDescription  
YOUR RESUME: $resumeText  
LANGUAGE: $lang  

**BEGIN JSON RESPONSE NOW (All text in \$lang language):**
$outputFormat
''';

      final userRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userId);

      final response = await llm.invoke(PromptValue.string(systemPrompt));
      final content = jsonDecode(response.output.content);
      final formatedResponse = AnalysisReport.fromMap(content);
      await _userUsageService.incrementAnalyses(userRef);

      return formatedResponse;
    } catch (e) {
      debugPrint("Error while analyzing resume : $e");
      rethrow;
    }
  }
}
