import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../theme/app_theme.dart';

/// ============================================================================
/// WIDGET: GlobeVideoLogo
/// ----------------------------------------------------------------------------
/// Reproduce en bucle un VIDEO del globo terraqueo girando (assets/video).
/// Util si en lugar del globo dibujado (RotatingGlobeLogo) prefieres mostrar
/// un render/animacion de video del planeta.
///
/// USO:
///   1. Coloca tu video en assets/video/globo.mp4 (ya declarado en pubspec).
///   2. Reemplaza el logo en LoginScreen por:  const GlobeVideoLogo()
///
/// Se reproduce en silencio, en loop, y recortado a un circulo para encajar
/// con la estetica del logo.
/// ============================================================================
class GlobeVideoLogo extends StatefulWidget {
  final double size;
  final String assetPath;
  const GlobeVideoLogo({
    super.key,
    this.size = 140,
    this.assetPath = 'assets/video/globo.mp4',
  });

  @override
  State<GlobeVideoLogo> createState() => _GlobeVideoLogoState();
}

class _GlobeVideoLogoState extends State<GlobeVideoLogo> {
  late final VideoPlayerController _controller;
  bool _listo = false;

  @override
  void initState() {
    super.initState();
    _controller = VideoPlayerController.asset(widget.assetPath)
      ..setLooping(true)
      ..setVolume(0)
      ..initialize().then((_) {
        if (!mounted) return;
        setState(() => _listo = true);
        _controller.play();
      }).catchError((_) {
        // Si el video no existe aun, no rompemos la UI.
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.size,
      height: widget.size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.gold, width: 2.5),
      ),
      child: ClipOval(
        child: _listo
            ? FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller.value.size.width,
                  height: _controller.value.size.height,
                  child: VideoPlayer(_controller),
                ),
              )
            : const Center(
                child: CircularProgressIndicator(color: AppColors.gold),
              ),
      ),
    );
  }
}
