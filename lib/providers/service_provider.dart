import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hire_iq/services/auth_service.dart';
import 'package:hire_iq/services/resume_submission_service.dart';
import 'package:hire_iq/services/user_usage_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part "service_provider.g.dart";

@riverpod
ResumeSubmissionService resumeSubmissionService(Ref ref) {
  return ResumeSubmissionService();
}

@riverpod
AuthService authService(Ref ref) {
  return AuthService();
}

@riverpod
UserUsageService userUsageService(Ref ref) {
  return UserUsageService();
}