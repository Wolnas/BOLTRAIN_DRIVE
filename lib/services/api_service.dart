import 'package:dio/dio.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../models/location_update.dart';

/// ============================================================================
/// SERVICIO: ApiService
/// ----------------------------------------------------------------------------
/// Encapsula TODA la comunicacion con el backend FastAPI:
///   - REST  (Dio)              -> POST /location  para enviar ubicaciones.
///   - WebSocket (web_socket_channel) -> recibir confirmaciones/estado en vivo.
///
/// El backend ya existe (gestiona cola FIFO, cola de prioridad, lista enlazada,
/// pila de historial). Aqui SOLO nos conectamos a el.
/// ============================================================================
class ApiService {
  /// IMPORTANTE: ajusta host y puerto al de tu backend.
  /// - Emulador Android: usa 10.0.2.2 para apuntar al "localhost" de tu PC.
  /// - Dispositivo fisico: usa la IP LAN de tu PC (ej. 192.168.x.x).
  static const String host = '10.0.2.2';
  static const int port = 8000;

  static const String _baseUrl = 'http://$host:$port';
  static const String _wsUrl = 'ws://$host:$port/ws';

  final Dio _dio;
  WebSocketChannel? _channel;

  ApiService()
      : _dio = Dio(BaseOptions(
          baseUrl: _baseUrl,
          connectTimeout: const Duration(seconds: 8),
          sendTimeout: const Duration(seconds: 8),
          receiveTimeout: const Duration(seconds: 8),
          headers: {'Content-Type': 'application/json'},
        ));

  /// Envia una ubicacion al backend.  POST /location
  /// Devuelve true si el server respondio 2xx.
  Future<bool> enviarUbicacion(LocationUpdate update) async {
    try {
      final response = await _dio.post('/location', data: update.toJson());
      final ok = response.statusCode != null &&
          response.statusCode! >= 200 &&
          response.statusCode! < 300;
      return ok;
    } on DioException catch (e) {
      // En Fase 1 solo registramos el error; no bloqueamos el viaje.
      // ignore: avoid_print
      print('[ApiService] Error enviando ubicacion: ${e.message}');
      return false;
    }
  }

  /// Abre el canal WebSocket para recibir mensajes del servidor en tiempo real
  /// (por ejemplo confirmaciones de recepcion o estado del sistema).
  Stream<dynamic>? conectarWebSocket() {
    try {
      _channel = WebSocketChannel.connect(Uri.parse(_wsUrl));
      return _channel!.stream;
    } catch (e) {
      // ignore: avoid_print
      print('[ApiService] No se pudo conectar al WebSocket: $e');
      return null;
    }
  }

  /// Cierra el canal WebSocket (al finalizar el viaje o cerrar sesion).
  void cerrarWebSocket() {
    _channel?.sink.close();
    _channel = null;
  }
}
