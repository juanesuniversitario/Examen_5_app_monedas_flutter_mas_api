import 'usuario.dart';

class LoginResponse {
  final Usuario usuario;
  final String token;

  LoginResponse({
    required this.usuario,
    required this.token,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      usuario: Usuario.fromJson(json['usuario']),
      token: json['token'],
    );
  }
}