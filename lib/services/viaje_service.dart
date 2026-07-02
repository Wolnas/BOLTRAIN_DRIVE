import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/api_config.dart';
import '../models/viaje.dart';

/// ============================================================================
/// SERVICIO: ViajeService
/// ----------------------------------------------------------------------------
/// Comunica la app del chofer con los endpoints /viajes/* del backend. Todas las
/// peticiones van autenticadas con el JWT guardado (Authorization: Bearer ...).
/// ============================================================================
class ViajeService {
  final Dio _dio = Dio(BaseOptions(
    baseUrl: ApiConfig.baseUrl,
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
    headers: {'Content-Type': 'application/json'},
  ));

  ViajeService() {
    // Adjunta el token JWT en cada peticion.
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final prefs = await SharedPreferences.getInstance();
        final token = prefs.getString(ApiConfig.tokenKey);
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        handler.next(options);
      },
    ));
  }

  /// Viajes del chofer que aun no estan finalizados.
  Future<List<Viaje>> misViajes() async {
    final res = await _dio.get('/viajes/mios');
    final lista = res.data as List<dynamic>;
    return lista
        .map((e) => Viaje.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// Inicia el viaje. Devuelve la respuesta del server, que incluye
  /// `numero_rastreo` y `solicitud_id` para la pagina del pedido (#5/#6).
  Future<Map<String, dynamic>> iniciar(int viajeId) async {
    final res = await _dio.post('/viajes/$viajeId/iniciar');
    return (res.data as Map<String, dynamic>?) ?? {};
  }

  Future<void> finalizar(int viajeId) async {
    await _dio.post('/viajes/$viajeId/finalizar');
  }

  /// Envia un punto GPS al backend. Devuelve true si el server respondio OK.
  Future<bool> enviarUbicacion(
    int viajeId, {
    required double lat,
    required double lng,
    required DateTime capturadoEn,
    double? velocidad,
  }) async {
    try {
      final res = await _dio.post('/viajes/$viajeId/ubicacion', data: {
        'lat': lat,
        'lng': lng,
        'capturado_en': capturadoEn.toUtc().toIso8601String(),
        'velocidad': velocidad,
      });
      return res.statusCode != null &&
          res.statusCode! >= 200 &&
          res.statusCode! < 300;
    } on DioException catch (e) {
      // ignore: avoid_print
      print('[ViajeService] Error enviando ubicacion: ${e.message}');
      return false;
    }
  }
}
