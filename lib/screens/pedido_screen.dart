import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/viaje.dart';
import '../theme/app_theme.dart';
import '../widgets/transmission_indicator.dart';

/// ============================================================================
/// PANTALLA: PedidoScreen
/// ----------------------------------------------------------------------------
/// Se abre justo despues de iniciar un viaje (#5). Muestra el ID de tracking
/// generado (#6), la ruta del pedido y el estado en vivo. El mapa con la ruta
/// A* se visualiza en el dashboard del administrador (decision de diseno).
/// ============================================================================
class PedidoScreen extends StatelessWidget {
  final Viaje viaje;
  final String? numeroRastreo;

  const PedidoScreen({super.key, required this.viaje, this.numeroRastreo});

  @override
  Widget build(BuildContext context) {
    final tracking = numeroRastreo ?? viaje.numeroRastreo ?? '—';
    return Scaffold(
      appBar: AppBar(title: const Text('Pedido en curso')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // --- ID de tracking ---
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ID de tracking',
                        style: TextStyle(color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: SelectableText(
                            tracking,
                            style: const TextStyle(
                              color: AppColors.gold,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Copiar',
                          icon: const Icon(Icons.copy, color: AppColors.gold),
                          onPressed: tracking == '—'
                              ? null
                              : () {
                                  Clipboard.setData(
                                      ClipboardData(text: tracking));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content:
                                            Text('ID de tracking copiado')),
                                  );
                                },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- Ruta del pedido ---
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      const Icon(Icons.route_outlined,
                          color: AppColors.gold, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text('${viaje.origen}  →  ${viaje.destino}',
                            style: const TextStyle(
                                color: AppColors.textPrimary,
                                fontWeight: FontWeight.w600)),
                      ),
                    ]),
                    const SizedBox(height: 10),
                    Row(children: [
                      const Icon(Icons.event,
                          color: AppColors.textSecondary, size: 15),
                      const SizedBox(width: 6),
                      Text('Fecha: ${viaje.fecha}',
                          style: TextStyle(color: AppColors.textSecondary)),
                    ]),
                    if (viaje.salidaProgramada != null) ...[
                      const SizedBox(height: 6),
                      Row(children: [
                        const Icon(Icons.schedule,
                            color: AppColors.textSecondary, size: 15),
                        const SizedBox(width: 6),
                        Text(
                          'Salida: ${viaje.salidaProgramada}',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ]),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // --- Transmision en vivo ---
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    TransmissionIndicator(activo: true),
                    const SizedBox(height: 8),
                    Text('Transmitiendo ubicación al centro de control…',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 13)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            OutlinedButton.icon(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back),
              label: const Text('VOLVER A MIS VIAJES'),
            ),
          ],
        ),
      ),
    );
  }
}
