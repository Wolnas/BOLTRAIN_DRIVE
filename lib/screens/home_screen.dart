import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../models/usuario.dart';
import '../models/viaje.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/viaje_service.dart';
import '../theme/app_theme.dart';
import '../widgets/rotating_globe_logo.dart';
import '../widgets/transmission_indicator.dart';
import 'login_screen.dart';
import 'pedido_screen.dart';

/// ============================================================================
/// PANTALLA: HomeScreen (principal del chofer)
/// ----------------------------------------------------------------------------
/// Carga los viajes asignados por el admin (GET /viajes/mios) y permite
/// Iniciar / Finalizar un viaje. Mientras un viaje esta en curso, transmite la
/// ubicacion GPS al backend cada pocos segundos.
/// ============================================================================
class HomeScreen extends StatefulWidget {
  final Usuario usuario;
  const HomeScreen({super.key, required this.usuario});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = AuthService();
  final _viajeService = ViajeService();
  late final LocationService _location;

  List<Viaje> _viajes = [];
  bool _cargando = true;
  String? _error;
  int? _viajeActivoId;
  bool _ultimoTxOk = false;
  StreamSubscription<bool>? _txSub;
  Timer? _ticker; // refresca el contador de salida cada segundo (#3)

  @override
  void initState() {
    super.initState();
    _location = LocationService(_viajeService);
    _txSub = _location.estadoTransmision.listen((ok) {
      if (mounted) setState(() => _ultimoTxOk = ok);
    });
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {}); // recalcula cuentas regresivas y el gate
    });
    _cargarViajes();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _txSub?.cancel();
    _location.dispose();
    super.dispose();
  }

  Future<void> _cargarViajes() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final viajes = await _viajeService.misViajes();
      if (!mounted) return;
      setState(() {
        _viajes = viajes;
        // Si el backend ya marca uno en_curso, reflejarlo.
        final enCurso = viajes.where((v) => v.enCurso).toList();
        _viajeActivoId = enCurso.isNotEmpty ? enCurso.first.id : _viajeActivoId;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudieron cargar los viajes. Revisa tu conexion.';
        _cargando = false;
      });
    }
  }

  Future<void> _iniciar(Viaje viaje) async {
    final ok = await _location.solicitarPermisos();
    if (!ok) {
      _msg('Activa la ubicacion y concede los permisos para iniciar.');
      return;
    }
    try {
      final resp = await _viajeService.iniciar(viaje.id);
      await _location.iniciar(viaje.id);
      setState(() => _viajeActivoId = viaje.id);
      await _cargarViajes();
      if (!mounted) return;
      // #5: redirige a la pagina del pedido con el ID de tracking (#6).
      Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => PedidoScreen(
          viaje: viaje,
          numeroRastreo: resp['numero_rastreo'] as String?,
        ),
      ));
    } on DioException catch (e) {
      final data = e.response?.data;
      final detalle = (data is Map && data['detail'] != null)
          ? data['detail'].toString()
          : 'No se pudo iniciar el viaje.';
      _msg(detalle); // p.ej. "Aun no es la hora de salida" (gate del servidor)
    } catch (_) {
      _msg('No se pudo iniciar el viaje.');
    }
  }

  Future<void> _finalizar(Viaje viaje) async {
    _location.detener();
    try {
      await _viajeService.finalizar(viaje.id);
    } catch (_) {
      // aunque falle la red, dejamos de transmitir localmente
    }
    setState(() => _viajeActivoId = null);
    await _cargarViajes();
    _msg('Viaje finalizado.');
  }

  Future<void> _cerrarSesion() async {
    _location.detener();
    await _auth.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _msg(String m) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(m)));

  @override
  Widget build(BuildContext context) {
    final u = widget.usuario;
    return Scaffold(
      appBar: AppBar(
        title: Image.asset('assets/images/boltrain_wordmark.png', height: 22),
        actions: [
          IconButton(
            tooltip: 'Actualizar',
            icon: const Icon(Icons.refresh, color: AppColors.gold),
            onPressed: _cargando ? null : _cargarViajes,
          ),
          IconButton(
            tooltip: 'Cerrar sesion',
            icon: const Icon(Icons.logout, color: AppColors.gold),
            onPressed: _cerrarSesion,
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.gold,
          onRefresh: _cargarViajes,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Center(child: RotatingGlobeLogo(size: 90)),
              const SizedBox(height: 20),
              _tarjetaChofer(u),
              const SizedBox(height: 22),
              Text('Mis viajes de hoy',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(color: AppColors.textPrimary)),
              const SizedBox(height: 12),
              ..._contenidoViajes(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tarjetaChofer(Usuario u) => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Bienvenido,',
                  style: TextStyle(color: AppColors.textSecondary)),
              Text(u.nombreCompleto,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(color: AppColors.gold)),
              const SizedBox(height: 4),
              Row(children: [
                const Icon(Icons.badge_outlined,
                    color: AppColors.gold, size: 16),
                const SizedBox(width: 6),
                Text('Chofer / transportista',
                    style: TextStyle(color: AppColors.textPrimary)),
              ]),
            ],
          ),
        ),
      );

  List<Widget> _contenidoViajes() {
    if (_cargando) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 40),
          child: Center(child: CircularProgressIndicator(color: AppColors.gold)),
        )
      ];
    }
    if (_error != null) {
      return [
        Padding(
          padding: const EdgeInsets.only(top: 30),
          child: Center(
            child: Text(_error!,
                style: const TextStyle(color: Colors.redAccent)),
          ),
        )
      ];
    }
    if (_viajes.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.only(top: 40),
          child: Column(
            children: [
              Icon(Icons.local_shipping_outlined,
                  color: AppColors.textSecondary, size: 48),
              SizedBox(height: 12),
              Text('Aun no tienes viajes asignados.',
                  style: TextStyle(color: AppColors.textSecondary)),
              SizedBox(height: 4),
              Text('Un administrador te asignara una ruta.',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
            ],
          ),
        )
      ];
    }
    return _viajes.map(_tarjetaViaje).toList();
  }

  Widget _tarjetaViaje(Viaje v) {
    final activo = _viajeActivoId == v.id;
    // Si hay un viaje activo, no se puede iniciar otro.
    final hayOtroActivo = _viajeActivoId != null && !activo;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.route_outlined,
                    color: AppColors.gold, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('${v.origen}  →  ${v.destino}',
                      style: const TextStyle(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Row(children: [
              const Icon(Icons.event, color: AppColors.textSecondary, size: 15),
              const SizedBox(width: 6),
              Text(v.fecha, style: TextStyle(color: AppColors.textSecondary)),
              const SizedBox(width: 12),
              _badgeEstado(activo ? 'en_curso' : v.estado),
            ]),
            const SizedBox(height: 14),
            if (activo) ...[
              TransmissionIndicator(activo: true),
              const SizedBox(height: 4),
              Text(
                _ultimoTxOk ? 'Ultimo envio OK' : 'Enviando…',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 12),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _finalizar(v),
                  icon: const Icon(Icons.stop_rounded),
                  label: const Text('FINALIZAR VIAJE'),
                ),
              ),
            ] else ...[
              // #3: contador hasta la hora exacta de salida.
              if (v.salidaProgramada != null && !v.horaCumplida) ...[
                _contadorSalida(v),
                const SizedBox(height: 12),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  // #4: solo habilitado cuando llega la hora de salida.
                  onPressed: (hayOtroActivo || !v.horaCumplida)
                      ? null
                      : () => _iniciar(v),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: Text(
                    hayOtroActivo
                        ? 'Finaliza el viaje activo primero'
                        : !v.horaCumplida
                            ? 'Disponible a la hora de salida'
                            : 'INICIAR VIAJE',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  /// #3: muestra el tiempo restante hasta la salida programada (HH:MM:SS).
  Widget _contadorSalida(Viaje v) {
    final s = v.segundosParaSalida;
    final h = (s ~/ 3600).toString().padLeft(2, '0');
    final m = ((s % 3600) ~/ 60).toString().padLeft(2, '0');
    final seg = (s % 60).toString().padLeft(2, '0');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.gold.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Text('Sale en',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
          const SizedBox(height: 2),
          Text('$h:$m:$seg',
              style: const TextStyle(
                  color: AppColors.gold,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2)),
        ],
      ),
    );
  }

  Widget _badgeEstado(String estado) {
    final Color color = estado == 'en_curso'
        ? AppColors.gold
        : estado == 'programado'
            ? AppColors.goldMuted
            : AppColors.inactive;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(estado,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w600)),
    );
  }
}
