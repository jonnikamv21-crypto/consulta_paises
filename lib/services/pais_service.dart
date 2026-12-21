
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/pais.dart';

class PaisService {
  final String url =
      'https://api.restcountries.com/countries/v5';

  final String apiKey = const String.fromEnvironment(
    'REST_COUNTRIES_API_KEY',
  );

  Future<List<Pais>> _consultar(
    Map<String, String> parametros,
  ) async {
    if (apiKey.isEmpty) {
      throw Exception(
        'No se encontró la API Key. Configura REST_COUNTRIES_API_KEY.',
      );
    }

    try {
      final uri = Uri.parse(url).replace(
        queryParameters: parametros,
      );

      final respuesta = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $apiKey',
          'Accept': 'application/json',
        },
      );

      if (respuesta.statusCode == 200) {
        final dynamic datos = jsonDecode(respuesta.body);

        if (datos is! Map || datos['data'] is! Map) {
          throw Exception(
            'La respuesta de la API no tiene el formato esperado.',
          );
        }

        final dynamic objetos = datos['data']['objects'];

        if (objetos is! List) {
          throw Exception(
            'No se encontró la lista de países.',
          );
        }

        final resultado = objetos.map<Pais>((elemento) {
          return Pais.fromJson(
            Map<String, dynamic>.from(elemento),
          );
        }).toList();

        // Comprobar los datos de la primera bandera.
for (int i = 0; i < resultado.length && i < 5; i++) {
  print('PAIS: ${resultado[i].nombre}');
  print('BANDERA: ${objetos[i]['flag']}');
  print('URL PNG: ${resultado[i].banderaUrl}');
  print('-------------------------');
}
        return resultado;
      }

      throw Exception(
        'Error HTTP ${respuesta.statusCode}: ${respuesta.body}',
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Pais>> obtenerPaises() async {
    return await _consultar({
      'limit': '25',
    });
  }

  Future<List<Pais>> buscarPais(String nombre) async {
    if (nombre.trim().isEmpty) {
      return obtenerPaises();
    }

    return await _consultar({
      'q': nombre.trim(),
      'limit': '25',
    });
  }
}
