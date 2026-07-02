import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// ============================================================================
/// WIDGET: TransmissionIndicator
/// ----------------------------------------------------------------------------
/// Punto pulsante que comunica visualmente el estado de transmision GPS:
///   - activo   -> punto DORADO que late (pulsa) suavemente.
///   - inactivo -> punto GRIS, estatico.
/// Coherente con la paleta negro/dorado y el look plano del proyecto.
/// ============================================================================
class TransmissionIndicator extends StatefulWidget {
  /// true cuando el viaje esta activo y se esta transmitiendo ubicacion.
  final bool activo;

  const TransmissionIndicator({super.key, required this.activo});

  @override
  State<TransmissionIndicator> createState() => _TransmissionIndicatorState();
}

class _TransmissionIndicatorState extends State<TransmissionIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Animacion de "latido" continuo (1 segundo, ida y vuelta).
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color color = widget.activo ? AppColors.gold : AppColors.inactive;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // El punto solo pulsa cuando esta activo; si no, queda fijo.
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final double escala =
                widget.activo ? (0.8 + _controller.value * 0.5) : 1.0;
            final double opacidad =
                widget.activo ? (0.5 + _controller.value * 0.5) : 1.0;
            return Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(opacidad),
                // Halo dorado sutil cuando transmite (sin sombras pesadas).
                boxShadow: widget.activo
                    ? [
                        BoxShadow(
                          color: AppColors.gold.withOpacity(0.4),
                          blurRadius: 8 * escala,
                          spreadRadius: 1,
                        )
                      ]
                    : null,
              ),
            );
          },
        ),
        const SizedBox(width: 10),
        Text(
          widget.activo ? 'Transmitiendo ubicacion' : 'Sin transmitir',
          style: TextStyle(
            color: widget.activo ? AppColors.textPrimary : AppColors.textSecondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
