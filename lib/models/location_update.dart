/// ============================================================================
/// MODELO: LocationUpdate
/// ----------------------------------------------------------------------------
/// Representa UNA actualizacion de ubicacion del chofer. Es exactamente el
/// objeto que se serializa a JSON y se envia al backend FastAPI en POST /location.
///
/// Contrato con el backend:
///   { "chofer_id": str, "tramo_id": str, "lat": float, "lng": float,
///     "timestamp": str }   // timestamp en formato ISO-8601 (UTC)
/// ============================================================================
class LocationUpdate {
  final String choferId; // ID simple del chofer (login Fase 1)
  final String tramoId;  // Tramo/ruta que el chofer esta recorriendo
  final double lat;      // Latitud capturada por el GPS
  final double lng;      // Longitud capturada por el GPS
  final DateTime timestamp; // Momento de la captura

  const LocationUpdate({
    required this.choferId,
    required this.tramoId,
    required this.lat,
    required this.lng,
    required this.timestamp,
  });

  /// Convierte el modelo al JSON que espera el backend.
  /// El timestamp se envia en ISO-8601 (UTC) para evitar ambiguedad horaria.
  Map<String, dynamic> toJson() => {
        'chofer_id': choferId,
        'tramo_id': tramoId,
        'lat': lat,
        'lng': lng,
        'timestamp': timestamp.toUtc().toIso8601String(),
      };

  @override
  String toString() =>
      'LocationUpdate(chofer=$choferId, tramo=$tramoId, lat=$lat, lng=$lng, ts=$timestamp)';
}
