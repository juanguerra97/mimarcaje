class LoginState {
  String username;
  String password;
  String cookie;
  DateTime generatedAt;

  LoginState(
    this.username,
    this.password,
    this.cookie,
    this.generatedAt,
  );
}