import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// ============================================================================
/// WIDGET: BrandLockup
/// ----------------------------------------------------------------------------
/// Lockup de marca de la app: el wordmark "BOLTRAIN" (PNG con fondo YA
/// transparente, se funde con el negro) + el subtitulo "DRIVE" flanqueado por
/// dos lineas doradas. Da una lectura limpia y premium, sin recuadros de PNG.
/// ============================================================================
class BrandLockup extends StatelessWidget {
  /// Ancho del wordmark "BOLTRAIN".
  final double width;

  const BrandLockup({super.key, this.width = 230});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Wordmark transparente -> se integra con el fondo de la app.
        Image.asset(
          'assets/images/boltrain_wordmark.png',
          width: width,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 12),
        // Subtitulo "DRIVE" entre dos lineas doradas.
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _linea(hastaGold: true), // se ilumina hacia el texto
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'DRIVE',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.gold,
                      letterSpacing: 8,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            _linea(hastaGold: false), // se apaga hacia afuera
          ],
        ),
      ],
    );
  }

  /// Pequena linea dorada degradada a transparente (detalle de estilo).
  /// [hastaGold] = true: transparente -> dorado (izquierda del texto).
  Widget _linea({required bool hastaGold}) {
    final colores = [AppColors.gold.withValues(alpha: 0), AppColors.gold];
    return Container(
      width: 28,
      height: 1.2,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: hastaGold ? colores : colores.reversed.toList(),
        ),
      ),
    );
  }
}
