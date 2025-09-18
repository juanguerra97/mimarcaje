import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:mimarcajecgc/services/login_service.dart';
import 'package:mimarcajecgc/services/encryption_service.dart';
import 'package:mimarcajecgc/widgets/login-widget.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  GetIt.I.registerSingleton<EncryptionService>(EncryptionService());
  GetIt.I.registerSingleton<LoginService>(LoginService());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mi Marcaje CGC',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
      ),
      //home: const MyHomePage(title: 'Mi Marcaje'),
      home: LoginWidget(),
    );
  }
}
