import 'package:flutter/material.dart';

import 'models/usuario.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

/// ============================================================================
/// PUNTO DE ENTRADA - BOLTRAIN DRIVE (app del chofer)
/// Proyecto academico INF220 - Estructuras de Datos
/// ============================================================================
void main() {
  runApp(const BoltrainDriveApp());
}

class BoltrainDriveApp extends StatelessWidget {
  const BoltrainDriveApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Boltrain Drive',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark, // tema negro/dorado centralizado
      home: const _Arranque(),
    );
  }
}

/// Pantalla de arranque: decide si el chofer ya tiene sesion iniciada
/// (token + usuario guardados) para llevarlo directo a Home, o al Login.
class _Arranque extends StatelessWidget {
  const _Arranque();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Usuario?>(
      future: AuthService().usuarioGuardado(),
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(color: AppColors.gold),
            ),
          );
        }
        final usuario = snap.data;
        return usuario == null
            ? const LoginScreen()
            : HomeScreen(usuario: usuario);
      },
    );
  }
}
