import 'package:flutter/material.dart';
import 'package:taller_1/models/usuario_perfil.dart';
import 'package:taller_1/services/auth_service.dart';
import 'package:taller_1/theme/appTheme.dart';

/// Pantalla 2: Autenticación (Login y Registro) conectada a Firebase Auth.
class AuthScreen extends StatefulWidget {
  final bool iniciarEnRegistro;

  const AuthScreen({super.key, this.iniciarEnRegistro = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

  late bool _esRegistro;
  bool _ocultarPass = true;
  bool _cargando = false;
  String _planSeleccionado = UsuarioPerfil.planesDisponibles.last;
  String? _mensajeError;

  static final _regexCorreo = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );

  @override
  void initState() {
    super.initState();
    _esRegistro = widget.iniciarEnRegistro;
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _correoCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('VESPERA')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _selectorPestanas(),
                  const SizedBox(height: 28),
                  Text(
                    _esRegistro ? 'Crea tu cuenta' : 'Bienvenido de nuevo',
                    style: AppTheme.tituloSeccion,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _esRegistro
                        ? 'Regístrate para acceder al catálogo completo.'
                        : 'Ingresa tus datos para continuar viendo.',
                    style: AppTheme.subtitulo,
                  ),
                  const SizedBox(height: 24),
                  if (_esRegistro) ...[
                    TextFormField(
                      controller: _nombreCtrl,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      validator: _validarNombre,
                      decoration: AppTheme.inputDecoracion(
                        etiqueta: 'Nombre completo',
                        icono: Icons.person_outline,
                        sugerencia: 'Ej. Mathew Castro',
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  TextFormField(
                    controller: _correoCtrl,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    validator: _validarCorreo,
                    decoration: AppTheme.inputDecoracion(
                      etiqueta: 'Correo electrónico',
                      icono: Icons.email_outlined,
                      sugerencia: 'usuario@correo.com',
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _passCtrl,
                    obscureText: _ocultarPass,
                    textInputAction: TextInputAction.done,
                    validator: _validarPassword,
                    onFieldSubmitted: (_) => _enviarFormulario(),
                    decoration: AppTheme.inputDecoracion(
                      etiqueta: 'Contraseña',
                      icono: Icons.lock_outline,
                      sufijo: IconButton(
                        icon: Icon(
                          _ocultarPass
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                        onPressed: () =>
                            setState(() => _ocultarPass = !_ocultarPass),
                      ),
                    ),
                  ),
                  if (_esRegistro) ...[
                    const SizedBox(height: 16),
                    _selectorPlan(),
                  ],
                  if (_mensajeError != null) ...[
                    const SizedBox(height: 16),
                    _alertaError(_mensajeError!),
                  ],
                  const SizedBox(height: 28),
                  ElevatedButton(
                    style: AppTheme.botonPrimario,
                    onPressed: _cargando ? null : _enviarFormulario,
                    child: _cargando
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : Text(_esRegistro ? 'Registrarme' : 'Ingresar'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _selectorPestanas() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppTheme.tarjeta,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          _tabItem('Iniciar sesión', !_esRegistro, () => _cambiarModo(false)),
          _tabItem('Crear cuenta', _esRegistro, () => _cambiarModo(true)),
        ],
      ),
    );
  }

  Widget _tabItem(String texto, bool activo, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: _cargando ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: activo ? AppTheme.primario : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.center,
          child: Text(
            texto,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: activo ? Colors.white : Colors.white60,
            ),
          ),
        ),
      ),
    );
  }

  Widget _selectorPlan() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Selecciona tu plan',
          style: TextStyle(color: Colors.white70, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final plan in UsuarioPerfil.planesDisponibles)
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(
                    right: plan == UsuarioPerfil.planesDisponibles.first ? 8 : 0,
                  ),
                  child: ChoiceChip(
                    label: SizedBox(
                      width: double.infinity,
                      child: Text(
                        plan,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    selected: _planSeleccionado == plan,
                    selectedColor: AppTheme.primario,
                    backgroundColor: AppTheme.tarjeta,
                    side: BorderSide(
                      color: _planSeleccionado == plan
                          ? AppTheme.primario
                          : Colors.white.withValues(alpha: 0.15),
                    ),
                    labelStyle: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: _planSeleccionado == plan
                          ? Colors.white
                          : Colors.white70,
                    ),
                    showCheckmark: false,
                    onSelected: _cargando
                        ? null
                        : (_) => setState(() => _planSeleccionado = plan),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _alertaError(String mensaje) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.primario.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.primario.withValues(alpha: 0.6)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: AppTheme.primario, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              mensaje,
              style: const TextStyle(color: Colors.white, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  void _cambiarModo(bool registro) {
    setState(() {
      _esRegistro = registro;
      _mensajeError = null;
    });
  }

  String? _validarNombre(String? valor) {
    final limpio = valor?.trim() ?? '';
    if (limpio.length < 2) {
      return 'Ingresa tu nombre completo (mínimo 2 caracteres).';
    }
    if (limpio.length > 80) {
      return 'El nombre no puede superar 80 caracteres.';
    }
    return null;
  }

  String? _validarCorreo(String? valor) {
    final limpio = valor?.trim() ?? '';
    if (limpio.isEmpty) {
      return 'Ingresa tu correo electrónico.';
    }
    if (!_regexCorreo.hasMatch(limpio)) {
      return 'Ingresa un correo electrónico válido.';
    }
    return null;
  }

  String? _validarPassword(String? valor) {
    final texto = valor ?? '';
    if (texto.isEmpty) {
      return 'Ingresa tu contraseña.';
    }
    if (_esRegistro && texto.length < 6) {
      return 'La contraseña debe tener al menos 6 caracteres.';
    }
    return null;
  }

  Future<void> _enviarFormulario() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _cargando = true;
      _mensajeError = null;
    });

    try {
      if (_esRegistro) {
        await AuthService.instancia.registrar(
          nombre: _nombreCtrl.text,
          correo: _correoCtrl.text,
          password: _passCtrl.text,
          plan: _planSeleccionado,
        );
      } else {
        await AuthService.instancia.iniciarSesion(
          correo: _correoCtrl.text,
          password: _passCtrl.text,
        );
      }

      if (!mounted) return;
      Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
    } catch (error) {
      if (!mounted) return;
      setState(() => _mensajeError = AuthService.mensajeError(error));
    } finally {
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }
}
