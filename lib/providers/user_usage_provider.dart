import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hire_iq/models/user_usage.dart';
import 'package:hire_iq/providers/service_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'auth_provider.dart';

part 'user_usage_provider.g.dart';

@riverpod
Future<UserUsage> userUsage(Ref ref) {
  final activeUser = ref.watch(activeUserProvider).value;
  final userRef = FirebaseFirestore.instance
      .collection("users")
      .doc(activeUser!.id);
  final userUsageService = ref.watch(userUsageServiceProvider);
  return userUsageService.getOrCreateUserUsage(userRef);
}