/// Signed-in person as exposed to the rest of the app.
/// The [id] is the Clerk user id (`user_...`), stored as text in Supabase.
class AuthUser {
  const AuthUser({required this.id, this.email, this.displayName});

  final String id;
  final String? email;
  final String? displayName;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is AuthUser &&
            other.id == id &&
            other.email == email &&
            other.displayName == displayName;
  }

  @override
  int get hashCode => Object.hash(id, email, displayName);
}
