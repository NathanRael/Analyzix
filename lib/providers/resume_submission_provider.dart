import 'package:flutter_riverpod/flutter_riverpod.dart' show Ref;
import 'package:hire_iq/models/resume_submission.dart';
import 'package:hire_iq/providers/auth_provider.dart';
import 'package:hire_iq/providers/service_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part "resume_submission_provider.g.dart";

@riverpod
Future<List<ResumeSubmission>> userResumeSubmissions(Ref ref) async {
  final activeUser = ref.watch(activeUserProvider).value;
  if (activeUser == null) {
    return Future.value([]);
  }
  final userId = activeUser.uid;
  return ref
      .watch(resumeSubmissionServiceProvider)
      .getUserResumeSubmissions(userId);
}


@riverpod
Future<ResumeSubmission> userResumeSubmission(
  Ref ref,
  String resumeSubmissionId,
) async {
  final activeUser = ref.watch(activeUserProvider).value;
  if (activeUser == null) {
    return Future.value(ResumeSubmission.fromJson({}));
  }
  final userId = activeUser.uid;
  return ref
      .watch(resumeSubmissionServiceProvider)
      .getUserResumeSubmission(userId, resumeSubmissionId);
}
