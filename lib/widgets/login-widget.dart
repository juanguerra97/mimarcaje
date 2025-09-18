import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:mimarcajecgc/models/login-state.dart';
import 'package:mimarcajecgc/services/login_service.dart';
import 'package:mimarcajecgc/widgets/main-marcaje-widget.dart';

class LoginWidget extends StatefulWidget {
  @override
  _LoginWidgetState createState() => _LoginWidgetState();
}

class _LoginWidgetState extends State<LoginWidget> {
  bool iniciandoSesion = true;
  final _usernameController = TextEditingController();
  final _passwordController = TextEditingController();

  final loginService = GetIt.I.get<LoginService>();

  @override
  void initState() {
    super.initState();
    _initLoginState();
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(30.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'Marcaje CGC',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.bold,
                  fontSize: 26,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Inicia sesión para continuar',
                style: TextStyle(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.normal,
                  fontSize: 18,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              SizedBox(height: 26),
              TextField(
                controller: _usernameController,
                enabled: !iniciandoSesion,
                decoration: InputDecoration(
                  labelText: 'Usuario',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                enabled: !iniciandoSesion,
                decoration: InputDecoration(
                  labelText: 'Contraseña',
                  border: OutlineInputBorder(),
                ),
                obscureText: true,
              ),
              SizedBox(height: 26),
              SizedBox(
                width: double.infinity,
                height: 49,
                child: ElevatedButton(
                  onPressed: !iniciandoSesion ? onLogin : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF3B62FF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    'Ingresar',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> onLogin() async {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    if (_usernameController.text.trim().isEmpty) {
      showError('Debes ingresar con tu usuario.');
      return;
    }
    setState(() {
      iniciandoSesion = true;
    });
    try {
      final username = _usernameController.text;
      final password = _passwordController.text;
      final cookie = await loginService.login(username, password);
      final loginState = LoginState(username, password, cookie, DateTime.now());
      await loginService.saveState(loginState);

      loginService.state = loginState;

      setState(() {
        iniciandoSesion = false;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MainMarcajeWidget(title: 'Marcaje'),
        ),
      );
    } on Exception catch (error) {
      setState(() {
        iniciandoSesion = false;
      });
      showError(error.toString());
    }
  }

  showError(String error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: Duration(seconds: 10),
        backgroundColor: Theme.of(context).colorScheme.errorContainer,
        content: Center(
          child: Text(error, style: TextStyle(color: Colors.white70)),
        ),
      ),
    );
  }

  Future<void> _initLoginState() async {
    try {
      loginService.state ??= await loginService.readState();
      if (loginService.state == null) {
        setState(() {
          iniciandoSesion = false;
        });
        return;
      }

      final state = loginService.state!;
      _usernameController.text = state.username;

      if (loginService.hasExpired()) {
        // refresh cookie after 3 hours
        loginService.state = await loginService.refresh();
      }

      setState(() {
        iniciandoSesion = false;
      });

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => MainMarcajeWidget(title: 'Marcaje'),
        ),
      );
    } on Exception catch (error) {
      setState(() {
        iniciandoSesion = false;
      });
      showError(error.toString());
    }
  }
}
