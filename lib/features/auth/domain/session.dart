/// Who is using the app right now.
///
/// The class is sealed, so a `switch` over it must cover all three cases.
sealed class Session {
  const Session();
}

final class SignedOut extends Session {
  const SignedOut({this.expired = false, this.email = ''});

  /// True when the server ended the session, so the customer is told why they
  /// have to sign in again.
  final bool expired;

  /// Fills in the sign-in form. Left empty when someone signs out, because the
  /// next person on this phone may not be the same customer.
  final String email;
}

/// The password was right, but the email address is not confirmed yet. This is
/// not signed in: nothing that belongs to the customer may be loaded.
final class Unverified extends Session {
  const Unverified(this.email);

  final String email;

  /// The address with most of the name hidden, such as `s•••@example.com`.
  String get maskedEmail {
    final at = email.indexOf('@');
    return at < 1 ? '•••' : '${email[0]}•••${email.substring(at)}';
  }
}

final class SignedIn extends Session {
  const SignedIn(this.email);

  final String email;
}
