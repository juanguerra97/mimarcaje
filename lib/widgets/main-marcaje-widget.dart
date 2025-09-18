import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:mimarcajecgc/services/login_service.dart';
import 'package:mimarcajecgc/widgets/login-widget.dart';
import 'package:mimarcajecgc/models/marcaje.dart';
import 'package:mimarcajecgc/services/marcaje.service.dart';
import 'package:mimarcajecgc/widgets/marcaje-widget.dart';

class MainMarcajeWidget extends StatefulWidget {
  final String title;

  MainMarcajeWidget({super.key, required this.title});

  @override
  State<MainMarcajeWidget> createState() => _MainMarcajeWidgetState();
}

class _MainMarcajeWidgetState extends State<MainMarcajeWidget> {

  final loginService = GetIt.I.get<LoginService>();
  late Future<List<Marcaje>> marcaje;
  int todayWeekday = DateTime.now().weekday;

  final DATE_FORMAT = DateFormat("dd/MM/yyyy");

  @override
  void initState() {
    super.initState();
    marcaje = getMarcaje();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
        actions: [
          IconButton(onPressed: onLogout, icon: const Icon(Icons.logout), tooltip: 'Salir',)
        ],
      ),
      body: FutureBuilder(
        future: marcaje,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: const CircularProgressIndicator());
          } else {
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            } else {
              return ListView.separated(
                physics: BouncingScrollPhysics(),
                itemCount: snapshot.data!.length,
                padding: EdgeInsets.all(5),
                itemBuilder: (context, index) {
                  final m = snapshot.data![index];
                  return MarcajeWidget(data: m, isToday: todayWeekday == m.dayOfWeek);
                },
                separatorBuilder: (context, index) => SizedBox(height: 4),
              );
            }
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: reload,
        child: Icon(Icons.refresh),
      ),
    );
  }

  Future<List<Marcaje>> getMarcaje() async {
    final today = DateTime.now();
    int fromDiff = today.weekday - 1;
    int toDiff = 0;
    if (today.weekday == 6 || today.weekday == 7) {
      fromDiff = 5 + (today.weekday - 5 - 1);
      toDiff = today.weekday - 5;
    }

    try {
      if (loginService.hasExpired()) {
        await loginService.refresh();
      }
      final cookie = loginService.state!.cookie;
      final data = await MarcajeService.getMarcaje(
        DATE_FORMAT.format(today.subtract(Duration(days: fromDiff))),
        DATE_FORMAT.format(today.subtract(Duration(days: toDiff))),
        cookie,
      );
      return List.from(data.data.reversed);
    } on Exception catch (error) {
      showError(error.toString());
      return [];
    }
  }

  reload() {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    setState(() {
      todayWeekday = DateTime.now().weekday;
      marcaje = getMarcaje();
    });
  }

  Future<void> onLogout() async {
    await loginService.logout();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder:
            (context) => LoginWidget(),
      ),
    );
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
}