import 'package:flutter/foundation.dart' show kIsWeb;

/// ============================================================================
/// Configuracion central de la API de Boltrain (FastAPI en boltrain-frontend/app).
/// ----------------------------------------------------------------------------
/// La URL base cambia segun donde corra la app:
///   - Web (Chrome): el backend esta en el mismo localhost.
///   - Emulador Android: 10.0.2.2 es el "localhost" de la PC.
///   - Dispositivo fisico: usa la IP LAN de tu PC (ej. http://192.168.1.20:8000).
/// ============================================================================
class ApiConfig {
  static const int _port = 8000;

  /// IP de tu PC en la red local (celular fisico en el MISMO WiFi).
  /// Si cambias de red, actualiza esta IP (mirala con: hostname -I).
  /// Emulador Android en vez de celular fisico: usa '10.0.2.2'.
  static const String _pcIp = '192.168.100.173';

  static String get baseUrl =>
      kIsWeb ? 'http://localhost:$_port' : 'http://$_pcIp:$_port';

  // Claves de almacenamiento local (mismas que usa el frontend React).
  static const String tokenKey = 'boltrain_token';
  static const String userKey = 'boltrain_user';
}
