/// ============================================================================
/// MODELO: Viaje
/// ----------------------------------------------------------------------------
/// Un viaje asignado al chofer por el admin (ruta + fecha + hora de salida).
/// Coincide con lo que devuelve el backend en GET /viajes/mios.
/// ============================================================================
class Viaje {
  final int id;
  final String fecha;
  final String estado; // 'programado' | 'en_curso' | 'finalizado'
  final String? empresa;
  final String origen;
  final String destino;
  final DateTime? salidaProgramada; // #3 momento exacto de salida
  final bool puedeIniciar;          // #4 gate calculado por el servidor
  final int? solicitudId;           // pedido enlazado
  final String? numeroRastreo;      // #6 ID de tracking (si ya se genero)

  const Viaje({
    required this.id,
    required this.fecha,
    required this.estado,
    required this.origen,
    required this.destino,
    this.empresa,
    this.salidaProgramada,
    this.puedeIniciar = true,
    this.solicitudId,
    this.numeroRastreo,
  });

  bool get enCurso => estado == 'en_curso';
  bool get programado => estado == 'programado';

  /// Segundos que faltan para la salida (0 si ya es la hora o no hay hora).
  int get segundosParaSalida {
    if (salidaProgramada == null) return 0;
    final diff = salidaProgramada!.difference(DateTime.now()).inSeconds;
    return diff > 0 ? diff : 0;
  }

  /// True cuando ya llego (o paso) la hora de salida.
  bool get horaCumplida =>
      salidaProgramada == null || DateTime.now().isAfter(salidaProgramada!);

  factory Viaje.fromJson(Map<String, dynamic> json) => Viaje(
        id: json['id'] as int,
        fecha: json['fecha']?.toString() ?? '',
        estado: json['estado'] as String,
        empresa: json['empresa'] as String?,
        origen: json['origen']?.toString() ?? '-',
        destino: json['destino']?.toString() ?? '-',
        salidaProgramada: json['salida_programada'] != null
            ? DateTime.tryParse(json['salida_programada'].toString())
            : null,
        puedeIniciar: json['puede_iniciar'] as bool? ?? true,
        solicitudId: json['solicitud_id'] as int?,
        numeroRastreo: json['numero_rastreo'] as String?,
      );
}
