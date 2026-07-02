import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// ============================================================================
/// WIDGET: RotatingGlobeLogo  (LOGO ANIMADO de BOLTRAIN DRIVE)
/// ----------------------------------------------------------------------------
/// Dibuja un GLOBO TERRAQUEO que gira sobre su propio eje vertical, en la
/// paleta negro/dorado del proyecto. Esta hecho 100% con CustomPainter, asi
/// que NO necesita ningun archivo de imagen ni video para funcionar (ideal
/// para el entregable academico: es liviano y siempre se ve igual).
///
/// El efecto de rotacion sobre su eje se logra desplazando la fase de los
/// meridianos (las lineas verticales) y comprimiendolos con un coseno, lo que
/// simula la curvatura de una esfera que rota.
///
/// ¿Quieres usar tu propia imagen/video del globo?  Mira las clases auxiliares
/// al final del archivo: [GlobeImageLogo] y [GlobeVideoLogo].
/// ============================================================================
class RotatingGlobeLogo extends StatefulWidget {
  /// Diametro del logo en pixeles logicos.
  final double size;

  const RotatingGlobeLogo({super.key, this.size = 140});

  @override
  State<RotatingGlobeLogo> createState() => _RotatingGlobeLogoState();
}

class _RotatingGlobeLogoState extends State<RotatingGlobeLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    // Una vuelta completa cada 8 segundos, en bucle infinito.
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _GlobePainter(rotacion: _controller.value * 2 * math.pi),
          );
        },
      ),
    );
  }
}

/// Pintor del globo. Dibuja el disco, los paralelos (lineas horizontales) y
/// los meridianos (lineas verticales) que se mueven para simular la rotacion.
class _GlobePainter extends CustomPainter {
  /// Angulo de rotacion acumulado (en radianes).
  final double rotacion;

  _GlobePainter({required this.rotacion});

  @override
  void paint(Canvas canvas, Size size) {
    final Offset centro = Offset(size.width / 2, size.height / 2);
    final double radio = size.width / 2 - 4;

    // 1) Disco del planeta: relleno oscuro (superficie surface) + borde dorado.
    final Paint disco = Paint()
      ..style = PaintingStyle.fill
      ..color = AppColors.surface;
    canvas.drawCircle(centro, radio, disco);

    final Paint borde = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..color = AppColors.gold;
    canvas.drawCircle(centro, radio, borde);

    // Recortamos todo lo que dibujemos al interior del disco.
    canvas.save();
    canvas.clipPath(Path()..addOval(Rect.fromCircle(center: centro, radius: radio)));

    final Paint linea = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = AppColors.goldMuted.withOpacity(0.7);

    // 2) Paralelos: lineas horizontales fijas (no rotan con el eje vertical),
    //    dibujadas como elipses para sugerir la curvatura de la esfera.
    for (int i = 1; i <= 4; i++) {
      final double dy = radio * i / 5;
      // hacia arriba y hacia abajo del ecuador
      for (final double signo in [-1.0, 1.0]) {
        final double y = centro.dy + signo * dy;
        final double semiAncho =
            radio * math.sqrt(1 - (dy / radio) * (dy / radio));
        final double semiAlto = semiAncho * 0.18; // achatamiento visual
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(centro.dx, y),
            width: semiAncho * 2,
            height: semiAlto * 2,
          ),
          linea,
        );
      }
    }
    // Ecuador (mas marcado).
    canvas.drawLine(
      Offset(centro.dx - radio, centro.dy),
      Offset(centro.dx + radio, centro.dy),
      linea,
    );

    // 3) Meridianos: lineas verticales que SE DESPLAZAN con [rotacion] para
    //    simular el giro del globo sobre su eje. Cada meridiano es una elipse
    //    cuyo ancho depende del coseno de su fase: cuando mira al frente es
    //    ancho, cuando va de canto se ve como una linea fina.
    const int numMeridianos = 6;
    for (int i = 0; i < numMeridianos; i++) {
      final double fase = rotacion + (i * 2 * math.pi / numMeridianos);
      final double cos = math.cos(fase);
      // Solo dibujamos los meridianos de la cara visible (cos hacia el frente).
      final double semiAncho = radio * cos.abs();
      final Paint pMer = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2
        ..color = AppColors.gold.withOpacity(0.35 + 0.4 * cos.abs());
      canvas.drawOval(
        Rect.fromCenter(
          center: centro,
          width: semiAncho * 2,
          height: radio * 2,
        ),
        pMer,
      );
    }

    canvas.restore();

    // 4) Brillo dorado tenue en el borde (acento, sin sombras pesadas).
    final Paint halo = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..color = AppColors.gold.withOpacity(0.12);
    canvas.drawCircle(centro, radio + 2, halo);
  }

  @override
  bool shouldRepaint(covariant _GlobePainter old) => old.rotacion != rotacion;
}

/// ----------------------------------------------------------------------------
/// OPCION ALTERNATIVA 1: usar una IMAGEN (PNG/JPG) del globo y rotarla.
/// Coloca tu archivo en assets/images/globo.png y descomenta el uso.
/// ----------------------------------------------------------------------------
class GlobeImageLogo extends StatefulWidget {
  final double size;
  final String assetPath;
  const GlobeImageLogo({
    super.key,
    this.size = 140,
    this.assetPath = 'assets/images/globo.png',
  });

  @override
  State<GlobeImageLogo> createState() => _GlobeImageLogoState();
}

class _GlobeImageLogoState extends State<GlobeImageLogo>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // RotationTransition gira la imagen en el plano. Para un efecto de "giro
    // sobre su eje vertical" mas realista se usa una Matrix4 con perspectiva
    // (rotationY); aqui mostramos la version simple por claridad academica.
    return RotationTransition(
      turns: _controller,
      child: Image.asset(
        widget.assetPath,
        width: widget.size,
        height: widget.size,
      ),
    );
  }
}
