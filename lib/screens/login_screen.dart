import 'package:flutter/material.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _userController = TextEditingController();
  final _passwordController = TextEditingController();
  
  bool _isLogin = true; 
  bool _isLoading = false;

  
  final String _userRequired = "test";
  final String _passRequired = "test2023";

  void _mostrarMensaje(String mensaje, {bool esError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: esError ? Colors.red : Colors.green,
      ),
    );
  }

  void _submit() async {
    setState(() => _isLoading = true);
    
    
    await Future.delayed(const Duration(seconds: 1));

    if (_isLogin) {
      
      if (_userController.text.trim() == _userRequired && _passwordController.text.trim() == _passRequired) {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      } else {
        _mostrarMensaje("Credenciales incorrectas. Intenta nuevamente.", esError: true);
      }
    } else {
      
      if (_userController.text.isNotEmpty && _passwordController.text.isNotEmpty) {
        _mostrarMensaje("Registro exitoso. Ahora inicia sesión.");
        setState(() => _isLogin = true);
      } else {
        _mostrarMensaje("Por favor llena todos los campos.", esError: true);
      }
    }
    
    if (mounted) setState(() => _isLoading = false);
  }

  
  void _resetPassword() {
    if (_userController.text.isEmpty) {
      _mostrarMensaje("Ingresa tu usuario en el campo superior para recuperar la contraseña", esError: true);
      return;
    }
    _mostrarMensaje("Se ha enviado un correo para recuperar la contraseña a ${_userController.text}");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Card(
            elevation: 8,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.storefront, size: 80, color: Colors.indigo.shade700),
                  const SizedBox(height: 10),
                  Text(
                    _isLogin ? "Iniciar Sesión" : "Crear Cuenta",
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _isLogin ? "" : "Registra un nuevo usuario",
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 30),
                  TextField(
                    controller: _userController,
                    decoration: InputDecoration(
                      labelText: 'Usuario',
                      prefixIcon: const Icon(Icons.person),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Contraseña',
                      prefixIcon: const Icon(Icons.lock),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (_isLoading)
                    const CircularProgressIndicator()
                  else
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: _submit,
                      child: Text(_isLogin ? "Ingresar" : "Registrarse", style: const TextStyle(fontSize: 18)),
                    ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => setState(() {
                      _isLogin = !_isLogin;
                      _userController.clear();
                      _passwordController.clear();
                    }),
                    child: Text(_isLogin ? "¿No tienes cuenta? Regístrate aquí" : "¿Ya tienes cuenta? Inicia sesión"),
                  ),
                  if (_isLogin)
                    TextButton(
                      onPressed: _resetPassword,
                      child: const Text("¿Olvidaste tu contraseña?", style: TextStyle(color: Colors.redAccent)),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}