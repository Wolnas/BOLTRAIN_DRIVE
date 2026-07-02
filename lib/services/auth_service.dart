import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/usuario.dart';

/// ============================================================================
/// SERVICIO: AuthService
/// ----------------------------------------------------------------------------
/// Maneja registro, login y sesion del chofer contra el backend FastAPI:
///   - POST /auth/register  -> crea la cuenta (tipo_usuario = transportista)
///   - POST /auth/login     -> devuelve { token, user }
/// Guarda el JWT y el usuario en el almacenamiento local (shared_preferences)
/// para mantener la sesion iniciada entre reinicios de la app.
/// ============================================================================
class AuthService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},
    // No lanzamos excepcion por codigos 4xx: los manejamos nosotros.
    validateStatus: (status) => status != null && status < 500,
  ));

  /// Registra un chofer. Todos los que usan BOLTRAIN DRIVE son 'transportista'.
  /// Devuelve el [Usuario] creado y deja la sesion iniciada (guarda el token).
  Future<Usuario> registrar({
    required String nombre,
    required String apellido,
    required String email,
    required String password,
    String? telefono,
    String pais = 'Bolivia',
    String? empresa,
    String? codigoEmpresa,
  }) async {
    final res = await _dio.post('/auth/register', data: {
      'tipo_usuario': 'transportista',
      'nombre': nombre,
      'apellido': apellido,
      'email': email,
      'telefono': telefono,
      'pais': pais,
      'empresa': empresa,
      'codigo_empresa': codigoEmpresa,
      'password': password,
    });

    if (res.statusCode == 200 || res.statusCode == 201) {
      return _guardarSesion(res.data);
    }
    // El backend devuelve { detail: "..." } en los errores.
    throw AuthException(_detalleError(res.data, 'No se pudo registrar'));
  }

  /// Inicia sesion con email + contrasena.
  Future<Usuario> login({
    required String email,
    required String password,
  }) async {
    final res = await _dio.post('/auth/login', data: {
      'email': email,
      'password': password,
    });

    if (res.statusCode == 200) {
      return _guardarSesion(res.data);
    }
    throw AuthException(_detalleError(res.data, 'Credenciales incorrectas'));
  }

  /// Cierra la sesion: borra token y usuario locales.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(ApiConfig.tokenKey);
    await prefs.remove(ApiConfig.userKey);
  }

  /// Devuelve el JWT guardado (o null si no hay sesion).
  Future<String?> tokenGuardado() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(ApiConfig.tokenKey);
  }

  /// Devuelve el usuario guardado (o null si no hay sesion iniciada).
  Future<Usuario?> usuarioGuardado() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(ApiConfig.userKey);
    if (raw == null) return null;
    return Usuario.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  // --- Helpers privados ---

  /// Guarda { token, user } de la respuesta y devuelve el Usuario.
  Future<Usuario> _guardarSesion(dynamic data) async {
    final map = data as Map<String, dynamic>;
    final token = map['token'] as String;
    final usuario = Usuario.fromJson(map['user'] as Map<String, dynamic>);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(ApiConfig.tokenKey, token);
    await prefs.setString(ApiConfig.userKey, jsonEncode(usuario.toJson()));
    return usuario;
  }

  String _detalleError(dynamic data, String porDefecto) {
    if (data is Map && data['detail'] != null) return data['detail'].toString();
    return porDefecto;
  }
}

/// Excepcion simple para mostrar mensajes de auth en la UI.
class AuthException implements Exception {
  final String mensaje;
  AuthException(this.mensaje);
  @override
  String toString() => mensaje;
}
