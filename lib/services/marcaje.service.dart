import 'package:http/http.dart' as http;
import 'dart:convert';

import '../models/marcaje.dart';

class MarcajeService {

  static Future<ResponseData> getMarcaje(String fromDate, String toDate, String cookie) async {
    final response = await http.get(
      Uri.parse('https://appweb.contraloria.gob.gt/bknRRHHInfoMarcaje/restresources/marcaje?fechaInit=$fromDate&fechaFin=$toDate'),
      headers: <String, String>{
      'Cookie': cookie,
      }
    );
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return responseDataFromJson(utf8.decode(response.bodyBytes));
    } else {
      throw Exception('Ocurrió un error al consultar marcaje. ${response.statusCode} ${response.reasonPhrase}');
    }
  }

}