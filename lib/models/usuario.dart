/// ============================================================================
/// MODELO: Usuario
/// ----------------------------------------------------------------------------
/// Representa al usuario autenticado (aqui siempre un chofer/transportista).
/// Coincide con el `UsuarioResponse` que devuelve el backend en /auth.
/// ============================================================================
class Usuario {
  final int id;
  final String tipoUsuario;
  final String nombre;
  final String apellido;
  final String email;
  final String? pais;
  final String? empresa;

  const Usuario({
    required this.id,
    required this.tipoUsuario,
    required this.nombre,
    required this.apellido,
    required this.email,
    this.pais,
    this.empresa,
  });

  String get nombreCompleto => '$nombre $apellido';

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
        id: json['id'] as int,
        tipoUsuario: json['tipo_usuario'] as String,
        nombre: json['nombre'] as String,
        apellido: json['apellido'] as String,
        email: json['email'] as String,
        pais: json['pais'] as String?,
        empresa: json['empresa'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'tipo_usuario': tipoUsuario,
        'nombre': nombre,
        'apellido': apellido,
        'email': email,
        'pais': pais,
        'empresa': empresa,
      };
}
