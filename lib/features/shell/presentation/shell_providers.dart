import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Whether the customer is signed in. A stand-in until there is real login.
///
/// Signed out unless the app is started with
/// `--dart-define=MOCK_SIGNED_IN=true`.
final mockSignedInProvider = Provider<bool>(
  (ref) => const bool.fromEnvironment('MOCK_SIGNED_IN'),
);
