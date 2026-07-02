import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/brand_lockup.dart';
import '../widgets/globe_video_logo.dart';
import 'home_screen.dart';
import 'register_screen.dart';

/// ============================================================================
/// PANTALLA: LoginScreen
/// ----------------------------------------------------------------------------
/// Inicio de sesion real del chofer con email + contrasena contra el backend
/// FastAPI (POST /auth/login). Si no tiene cuenta, va a la pantalla de registro.
/// ============================================================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = AuthService();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  bool _cargando = false;
  bool _verPass = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _ingresar() async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;

    if (email.isEmpty || pass.isEmpty) {
      _mostrar('Ingresa tu email y contrasena.');
      return;
    }

    setState(() => _cargando = true);
    try {
      final usuario = await _auth.login(email: email, password: pass);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => HomeScreen(usuario: usuario)),
      );
    } on AuthException catch (e) {
      _mostrar(e.mensaje);
    } catch (_) {
      _mostrar('No se pudo conectar con el servidor. Revisa tu conexion.');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _mostrar(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo: globo terraqueo girando (video).
                const GlobeVideoLogo(size: 130),
                const SizedBox(height: 22),
                // Lockup de marca (wordmark transparente + "DRIVE").
                const BrandLockup(width: 230),
                const SizedBox(height: 36),

                // Email
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Correo electronico',
                    hintText: 'chofer@empresa.com',
                    prefixIcon:
                        Icon(Icons.email_outlined, color: AppColors.gold),
                  ),
                ),
                const SizedBox(height: 16),

                // Contrasena
                TextField(
                  controller: _passCtrl,
                  obscureText: !_verPass,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: InputDecoration(
                    labelText: 'Contrasena',
                    prefixIcon:
                        const Icon(Icons.lock_outline, color: AppColors.gold),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _verPass ? Icons.visibility_off : Icons.visibility,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => setState(() => _verPass = !_verPass),
                    ),
                  ),
                ),
                const SizedBox(height: 28),

                // Boton primario: ingresar
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _cargando ? null : _ingresar,
                    child: _cargando
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                                color: Colors.black, strokeWidth: 2.5),
                          )
                        : const Text('INGRESAR'),
                  ),
                ),
                const SizedBox(height: 16),

                // Ir a registro
                TextButton(
                  onPressed: _cargando
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute(
                                builder: (_) => const RegisterScreen()),
                          ),
                  child: RichText(
                    text: const TextSpan(
                      text: 'No tienes cuenta? ',
                      style: TextStyle(color: AppColors.textSecondary),
                      children: [
                        TextSpan(
                          text: 'Registrate',
                          style: TextStyle(
                              color: AppColors.gold,
                              fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
