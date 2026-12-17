import 'package:flutter/material.dart';
import 'package:taller_1/screens/catalogoScreen.dart';
import 'package:taller_1/theme/appTheme.dart';

/// Pantalla 2: Autenticación (Login y Registro).
/// Alterna entre ambos formularios mediante pestañas y navega al Catálogo.
class AuthScreen extends StatefulWidget {
  final bool iniciarEnRegistro;

  const AuthScreen({super.key, this.iniciarEnRegistro = false});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late bool _esRegistro;
  bool _ocultarPass = true;

  final _nombreCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();
  final _passCtrl = TextEditingController();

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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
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
              TextField(
                controller: _nombreCtrl,
                decoration: AppTheme.inputDecoracion(
                  etiqueta: 'Nombre completo',
                  icono: Icons.person_outline,
                  sugerencia: 'Ej. Mathew Castro',
                ),
              ),
              const SizedBox(height: 16),
            ],
            TextField(
              controller: _correoCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: AppTheme.inputDecoracion(
                etiqueta: 'Correo electrónico',
                icono: Icons.email_outlined,
                sugerencia: 'usuario@correo.com',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _passCtrl,
              obscureText: _ocultarPass,
              decoration: AppTheme.inputDecoracion(
                etiqueta: 'Contraseña',
                icono: Icons.lock_outline,
                sufijo: IconButton(
                  icon: Icon(
                    _ocultarPass ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () => setState(() => _ocultarPass = !_ocultarPass),
                ),
              ),
            ),
            const SizedBox(height: 28),
            ElevatedButton(
              style: AppTheme.botonPrimario,
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const CatalogoScreen()),
                );
              },
              child: Text(_esRegistro ? 'Registrarme' : 'Ingresar'),
            ),
          ],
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
          _tabItem(
            'Iniciar sesión',
            !_esRegistro,
            () => setState(() => _esRegistro = false),
          ),
          _tabItem(
            'Crear cuenta',
            _esRegistro,
            () => setState(() => _esRegistro = true),
          ),
        ],
      ),
    );
  }

  Widget _tabItem(String texto, bool activo, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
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
}
