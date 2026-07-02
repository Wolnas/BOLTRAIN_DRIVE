import 'dart:async';

import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import 'viaje_service.dart';

/// ============================================================================
/// SERVICIO: LocationService
/// ----------------------------------------------------------------------------
/// Mientras un viaje esta activo, captura el GPS periodicamente y lo envia al
/// backend (POST /viajes/{id}/ubicacion) a traves de ViajeService.
///
/// NOTA background (Fase 1): usamos geolocator + Timer. Para tracking robusto
/// con la app cerrada se migraria a un Foreground Service; los permisos ya
/// estan declarados en el AndroidManifest.
/// ============================================================================
class LocationService {
  final ViajeService _viajes;
  final Duration intervalo;

  Timer? _timer;
  int? _viajeActivoId;

  /// Emite true/false cada vez que se transmite (o falla) una ubicacion.
  final StreamController<bool> _txController =
      StreamController<bool>.broadcast();
  Stream<bool> get estadoTransmision => _txController.stream;

  int? get viajeActivoId => _viajeActivoId;
  bool get transmitiendo => _viajeActivoId != null;

  LocationService(this._viajes, {this.intervalo = const Duration(seconds: 7)});

  /// Pide permisos de ubicacion (incluido background). true si quedan minimos.
  Future<bool> solicitarPermisos() async {
    if (!await Geolocator.isLocationServiceEnabled()) return false;

    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.denied ||
        permiso == LocationPermission.deniedForever) {
      return false;
    }
    // Ubicacion en segundo plano (Android 10+); si la niega, seguimos en 1er plano.
    // En web este permiso no existe y puede lanzar: lo ignoramos.
    try {
      await Permission.locationAlways.request();
    } catch (_) {}
    return true;
  }

  /// Empieza a transmitir la ubicacion del viaje indicado.
  Future<void> iniciar(int viajeId) async {
    if (_viajeActivoId != null) return;
    _viajeActivoId = viajeId;
    await _capturarYEnviar();
    _timer = Timer.periodic(intervalo, (_) => _capturarYEnviar());
  }

  /// Detiene la transmision.
  void detener() {
    _timer?.cancel();
    _timer = null;
    _viajeActivoId = null;
  }

  Future<void> _capturarYEnviar() async {
    final id = _viajeActivoId;
    if (id == null) return;
    try {
      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final ok = await _viajes.enviarUbicacion(
        id,
        lat: pos.latitude,
        lng: pos.longitude,
        capturadoEn: DateTime.now(),
        velocidad: pos.speed,
      );
      _txController.add(ok);
    } catch (e) {
      // ignore: avoid_print
      print('[LocationService] Error capturando/enviando GPS: $e');
      _txController.add(false);
    }
  }

  void dispose() {
    detener();
    _txController.close();
  }
}
