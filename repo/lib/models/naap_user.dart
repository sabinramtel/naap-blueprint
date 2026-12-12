/// A signed-in account. Passwords are never kept here; Firebase holds them.
/// [uid] is the Firebase account id, used for the user's folder in Firestore.
class NaapUser {
  final String uid;
  final String name;
  final String email;
  final bool emailVerified;

  const NaapUser({this.uid = '', required this.name, required this.email, this.emailVerified = false});

  NaapUser copyWith({String? name, bool? emailVerified}) => NaapUser(
        uid: uid,
        name: name ?? this.name,
        email: email,
        emailVerified: emailVerified ?? this.emailVerified,
      );
}
