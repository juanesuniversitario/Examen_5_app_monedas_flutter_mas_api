import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/login_response.dart';
import '../models/moneda.dart';
import '../models/cambio_moneda.dart';

class ApiService {
  static const String baseUrl = 'http://192.168.1.7:8080';
  static String? _token;

  static void setToken(String token) {
    _token = token;
  }


  static Future<LoginResponse> login(String usuario, String clave) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/usuarios/validar/$usuario/$clave'),
    );

    if (response.statusCode == 200) {
      return LoginResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Error en login: ${response.statusCode}');
    }
  }


  static Future<List<Moneda>> getMonedas() async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/monedas/listar'),
      headers: {
        'Authorization': 'Bearer $_token',
      },
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => Moneda.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener monedas: ${response.statusCode}');
    }
  }


  static Future<List<CambioMoneda>> getCambiosPorPeriodo(
    int idMoneda, 
    String desde, 
    String hasta
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/api/monedas/listarporperiodo'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_token',
      },
      body: json.encode({
        'idMoneda': idMoneda,
        'desde': desde,
        'hasta': hasta,
      }),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = json.decode(response.body);
      return jsonList.map((json) => CambioMoneda.fromJson(json)).toList();
    } else {
      throw Exception('Error al obtener cambios: ${response.statusCode}');
    }
  }
}