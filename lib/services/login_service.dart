import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:get_it/get_it.dart';
import 'package:mimarcajecgc/models/login-state.dart';
import 'package:mimarcajecgc/services/encryption_service.dart';

final String LOGIN_URL =
    'https://appweb.contraloria.gob.gt/Plataforma/j_security_check';

class LoginService {
  final encrypter = GetIt.I.get<EncryptionService>();
  LoginState? state;

  Future<String> login(String username, String password) async {
    final http.Client client = http.Client();

    final request = http.Request('POST', Uri.parse(LOGIN_URL));
    request.headers.addAll(<String, String>{
      'Content-Type': 'application/x-www-form-urlencoded',
    });
    request.body = 'j_username=$username&j_password=$password';
    request.encoding = Encoding.getByName('utf-8')!;
    request.followRedirects = false;

    final response = await client.send(request);
    if (response.statusCode == 303) {
      return response.headers['set-cookie']!;
    } else if (response.statusCode == 403) {
      throw Exception(
        "Credenciales inválidas. ${response.statusCode} ${response.reasonPhrase}",
      );
    } else {
      throw Exception(
        'Error al iniciar sesión. ${response.statusCode} ${response.reasonPhrase}',
      );
    }
  }

  Future<void> logout() async {
    final SharedPreferences store = await SharedPreferences.getInstance();
    await store.clear();
    state = null;
  }

  // utiliza las credenciales del usuario logueado para obtener una nueva cookie
  // almacena la nueva cookie obtenida en el almacenamiento
  Future<LoginState> refresh() async {
    final cookie = await login(state!.username, state!.password);
    final newState = LoginState(
      state!.username,
      state!.password,
      cookie,
      DateTime.now(),
    );
    await saveState(newState);
    state = newState;
    return newState;
  }

  // lee informacion de usuario logueado del almacenamiento
  Future<LoginState?> readState() async {
    final SharedPreferences store = await SharedPreferences.getInstance();
    final username = store.getString('username');
    final encryptedPassword = store.getString('password');
    String? cookie = store.getString('cookie');
    final strGeneratedAt = store.getString('generatedAt');
    if (username == null ||
        encryptedPassword == null ||
        cookie == null ||
        strGeneratedAt == null) {
      await store.clear();
      return null;
    }

    final password = await encrypter.decryptValue(encryptedPassword);

    return LoginState(
      username,
      password,
      cookie,
      DateTime.parse(strGeneratedAt),
    );
  }

  // guarda información de usuario logueado en el almacenamiento del dispositivo
  Future<void> saveState(LoginState state) async {
    final SharedPreferences store = await SharedPreferences.getInstance();

    store.setString('username', state.username);
    store.setString('cookie', state.cookie);
    store.setString('password', await encrypter.encryptValue(state.password));
    store.setString('generatedAt', state.generatedAt.toIso8601String());
  }

  bool hasExpired() {
    if (state == null) {
      return false;
    }
    final timeDif = DateTime.now().difference(state!.generatedAt);
    return timeDif.inMinutes >= 60;
  }
}
