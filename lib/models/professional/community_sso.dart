/// The Discourse single sign-on payload that arrives on the community link
/// (`?sso=&sig=`), exchanged for the community address by `GET /sso`.
class CommunitySso {
  const CommunitySso({required this.sso, required this.sig});

  final String sso;
  final String sig;

  /// Both values are needed for the handshake (web: `if (sso && sig)`).
  bool get hasHandshake => sso.isNotEmpty && sig.isNotEmpty;
}
