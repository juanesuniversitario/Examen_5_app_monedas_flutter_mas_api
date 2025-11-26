class Usuario {
  final int id;
  final String usuario;
  final String nombre;
  final String clave;
  final dynamic roles;

  Usuario({
    required this.id,
    required this.usuario,
    required this.nombre,
    required this.clave,
    this.roles,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'],
      usuario: json['usuario'],
      nombre: json['nombre'],
      clave: json['clave'],
      roles: json['roles'],
    );
  }
}