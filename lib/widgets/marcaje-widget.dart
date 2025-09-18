import 'package:flutter/material.dart';
import 'package:mimarcajecgc/models/marcaje.dart';

class MarcajeWidget extends StatelessWidget {
  final Marcaje data;
  final bool isToday;

  const MarcajeWidget({super.key, required this.data, required this.isToday});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color:
            isToday
                ? Theme.of(context).colorScheme.surfaceContainerHighest
                : Theme.of(context).hoverColor,
        borderRadius: BorderRadius.all(Radius.circular(5)),
      ),
      padding: EdgeInsets.all(10),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.dia.trim(),
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              Text(data.fecha.trim(), style: TextStyle(fontSize: 14)),
            ],
          ),
          SizedBox(width: 10),
          Expanded(
            child: Center(
              child: Text(
                data.motivoPrincipal ?? '',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6A94C4),
                ),
              ),
            ),
          ),
          SizedBox(width: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Column(
                children: [
                  Column(
                    children: [
                      Row(
                        children: [
                          Text(data.entrada ?? '--:--:--'),
                          SizedBox(width: 4),
                          Icon(
                            Icons.login,
                            size: 20,
                            color:
                                data.entrada != null
                                    ? Colors.green
                                    : Colors.amber,
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 3),
                  Column(
                    children: [
                      Row(
                        children: [
                          Text(data.salida ?? '--:--:--'),
                          SizedBox(width: 4),
                          Icon(
                            Icons.logout,
                            size: 20,
                            color:
                                data.salida != null
                                    ? Colors.green
                                    : Colors.amber,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
