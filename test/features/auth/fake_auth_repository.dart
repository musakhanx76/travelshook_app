import 'dart:async';

import 'package:travelshook_app/features/auth/domain/auth_repository.dart';
import 'package:travelshook_app/features/auth/domain/session.dart';

/// Waits until the test decides how the request ends.
class FakeAuthRepository implements AuthRepository {
  Completer<Session> answer = Completer();
  Completer<void> resendAnswer = Completer();
  AuthException? signOutError;

  final List<(String, String)> signIns = [];
  final List<String> resends = [];
  int signOuts = 0;

  /// Ends the running request with [problem] and gets ready for the next one.
  void fail(AuthProblem problem) {
    answer.completeError(AuthException(problem));
    answer = Completer();
  }

  @override
  Future<Session> signIn({required String email, required String password}) {
    signIns.add((email, password));
    return answer.future;
  }

  @override
  Future<void> resendConfirmation(String email) {
    resends.add(email);
    return resendAnswer.future;
  }

  @override
  Future<void> signOut() async {
    signOuts++;
    if (signOutError case final error?) throw error;
  }
}
