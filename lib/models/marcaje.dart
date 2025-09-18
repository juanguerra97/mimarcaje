
import 'dart:convert';

ResponseData responseDataFromJson(String str) => ResponseData.fromJson(json.decode(str));

String responseDataToJson(ResponseData data) => json.encode(data.toJson());

class ResponseData {
    List<Marcaje> data;
    int diferenciaTotal;

    ResponseData({
        required this.data,
        required this.diferenciaTotal,
    });

    factory ResponseData.fromJson(Map<String, dynamic> json) => ResponseData(
        data: List<Marcaje>.from(json["data"].map((x) => Marcaje.fromJson(x))),
        diferenciaTotal: json["diferenciaTotal"],
    );

    Map<String, dynamic> toJson() => {
        "data": List<dynamic>.from(data.map((x) => x.toJson())),
        "diferenciaTotal": diferenciaTotal,
    };
}

class Marcaje {
    String dia;
    int diferenciaEntradaHora;
    int diferenciaEntradaMinuto;
    String? diferenciaSalida;
    String? entrada;
    String fecha;
    String? salida;
    String? ausencia;
    String? motivoPrincipal;
    int dayOfWeek;

    Marcaje({
        required this.dia,
        required this.diferenciaEntradaHora,
        required this.diferenciaEntradaMinuto,
        this.diferenciaSalida,
        required this.entrada,
        required this.fecha,
        required this.salida,
        this.ausencia,
        this.motivoPrincipal,
        required this.dayOfWeek,
    });

    factory Marcaje.fromJson(Map<String, dynamic> json) => Marcaje(
        dia: json["dia"],
        diferenciaEntradaHora: json["diferenciaEntradaHora"],
        diferenciaEntradaMinuto: json["diferenciaEntradaMinuto"],
        diferenciaSalida: json["diferenciaSalida"],
        entrada: json["entrada"] == '00:00:00' ? null : json["entrada"],
        fecha: json["fecha"],
        salida: json["salida"] == '00:00:00' ? null : json["salida"],
        ausencia: json["ausencia"],
        motivoPrincipal: json["motivoPrincipal"],
        dayOfWeek: switch(json["dia"].toUpperCase()) {
          'LUNES' => 1,
          'MARTES' => 2,
          'MIÉRCOLES' => 3,
          'JUEVES' => 4,
          'VIERNES' => 5,
          'SÁBADO' => 6,
          'DOMINGO' => 7,
          _ => 0
        }
    );

    Map<String, dynamic> toJson() => {
        "dia": dia,
        "diferenciaEntradaHora": diferenciaEntradaHora,
        "diferenciaEntradaMinuto": diferenciaEntradaMinuto,
        "diferenciaSalida": diferenciaSalida,
        "entrada": entrada,
        "fecha": fecha,
        "salida": salida,
        "ausencia": ausencia,
        "motivoPrincipal": motivoPrincipal,
    };
}

