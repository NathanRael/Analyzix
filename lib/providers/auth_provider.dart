import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' show Ref;
import 'package:hire_iq/providers/service_provider.dart'
    show authServiceProvider;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part "auth_provider.g.dart";

@riverpod
Future<User?> activeUser(Ref ref) {
  return ref.watch(authServiceProvider).getActiveUser();
}
