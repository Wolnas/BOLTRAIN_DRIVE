import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

/// ============================================================================
/// PANTALLA: RegisterScreen
/// ----------------------------------------------------------------------------
/// Registro del chofer (transportista) contra el backend FastAPI
/// (POST /auth/register). Como esta app es SOLO para choferes, el tipo de
/// usuario queda fijo en 'transportista' (no se pide elegirlo).
///
/// Campos: nombre, apellido, email, telefono, empresa, pais y contrasena.
/// ============================================================================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _auth = AuthService();
  final _formKey = GlobalKey<FormState>();

  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _telefonoCtrl = TextEditingController();
  final _empresaCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _passConfirmCtrl = TextEditingController();

  final _codigoCtrl = TextEditingController();

  String _pais = 'Bolivia';
  bool _cargando = false;
  bool _usarCodigo = true; // #7: true = codigo de empresa, false = libre

  static const List<String> _paises = [
    'Bolivia', 'Argentina', 'Chile', 'Peru', 'Brasil', 'Paraguay', 'Otro',
  ];

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _emailCtrl.dispose();
    _telefonoCtrl.dispose();
    _empresaCtrl.dispose();
    _codigoCtrl.dispose();
    _passCtrl.dispose();
    _passConfirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _registrar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _cargando = true);
    try {
      final usuario = await _auth.registrar(
        nombre: _nombreCtrl.text.trim(),
        apellido: _apellidoCtrl.text.trim(),
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text,
        telefono: _telefonoCtrl.text.trim(),
        pais: _pais,
        empresa: (_usarCodigo || _empresaCtrl.text.trim().isEmpty)
            ? null
            : _empresaCtrl.text.trim(),
        codigoEmpresa:
            _usarCodigo ? _codigoCtrl.text.trim().toUpperCase() : null,
      );
      if (!mounted) return;
      // Registro exitoso -> sesion iniciada -> a la pantalla principal.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => HomeScreen(usuario: usuario)),
        (route) => false,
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
      appBar: AppBar(title: const Text('Crear cuenta de chofer')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Registrate como transportista de Boltrain.',
                  style: TextStyle(color: AppColors.textSecondary),
                ),
                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: _campo(_nombreCtrl, 'Nombre',
                          icon: Icons.person_outline,
                          validator: _requerido),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _campo(_apellidoCtrl, 'Apellido',
                          validator: _requerido),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                _campo(_emailCtrl, 'Correo electronico',
                    icon: Icons.email_outlined,
                    keyboard: TextInputType.emailAddress,
                    validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Requerido';
                  if (!v.contains('@')) return 'Email invalido';
                  return null;
                }),
                const SizedBox(height: 14),

                _campo(_telefonoCtrl, 'Telefono (opcional)',
                    icon: Icons.phone_outlined,
                    keyboard: TextInputType.phone),
                const SizedBox(height: 14),

                // #7: elegir entre unirse con codigo de empresa o registrarse libre.
                Text('¿Cómo te registras?',
                    style: TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(
                        value: true,
                        label: Text('Código de empresa'),
                        icon: Icon(Icons.key_outlined)),
                    ButtonSegment(
                        value: false,
                        label: Text('Libre'),
                        icon: Icon(Icons.person_pin_circle_outlined)),
                  ],
                  selected: {_usarCodigo},
                  onSelectionChanged: (s) =>
                      setState(() => _usarCodigo = s.first),
                ),
                const SizedBox(height: 14),

                if (_usarCodigo)
                  _campo(_codigoCtrl, 'Código de empresa',
                      icon: Icons.qr_code_2_outlined, validator: (v) {
                    if (!_usarCodigo) return null;
                    if (v == null || v.trim().isEmpty) {
                      return 'Ingresa el código o elige "Libre"';
                    }
                    return null;
                  })
                else
                  _campo(_empresaCtrl, 'Empresa (opcional)',
                      icon: Icons.business_outlined),
                const SizedBox(height: 14),

                // Pais (dropdown)
                DropdownButtonFormField<String>(
                  value: _pais,
                  dropdownColor: AppColors.surface,
                  style: const TextStyle(color: AppColors.textPrimary),
                  decoration: const InputDecoration(
                    labelText: 'Pais',
                    prefixIcon:
                        Icon(Icons.public_outlined, color: AppColors.gold),
                  ),
                  items: _paises
                      .map((p) =>
                          DropdownMenuItem(value: p, child: Text(p)))
                      .toList(),
                  onChanged: (v) => setState(() => _pais = v ?? 'Bolivia'),
                ),
                const SizedBox(height: 14),

                _campo(_passCtrl, 'Contrasena',
                    icon: Icons.lock_outline,
                    obscure: true, validator: (v) {
                  if (v == null || v.length < 8) {
                    return 'Minimo 8 caracteres';
                  }
                  return null;
                }),
                const SizedBox(height: 14),

                _campo(_passConfirmCtrl, 'Confirmar contrasena',
                    icon: Icons.lock_outline,
                    obscure: true, validator: (v) {
                  if (v != _passCtrl.text) return 'No coincide';
                  return null;
                }),
                const SizedBox(height: 28),

                ElevatedButton(
                  onPressed: _cargando ? null : _registrar,
                  child: _cargando
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              color: Colors.black, strokeWidth: 2.5),
                        )
                      : const Text('CREAR CUENTA'),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Campo de texto reutilizable con el estilo del tema.
  Widget _campo(
    TextEditingController ctrl,
    String label, {
    IconData? icon,
    bool obscure = false,
    TextInputType? keyboard,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure,
      keyboardType: keyboard,
      style: const TextStyle(color: AppColors.textPrimary),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon:
            icon != null ? Icon(icon, color: AppColors.gold) : null,
      ),
      validator: validator,
    );
  }

  String? _requerido(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Requerido' : null;
}
