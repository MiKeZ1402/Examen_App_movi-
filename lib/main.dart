import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'screens/login_screen.dart';

void main() async {
  // Asegura que los bindings de Flutter estén listos antes de iniciar Firebase
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializamos Firebase usando tus credenciales exactas
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: "AIzaSyDKr1BnsKF3A38lfMaC3aNPmPIraDi_IZg",
      authDomain: "computacionmiguel-54b76.firebaseapp.com",
      projectId: "computacionmiguel-54b76",
      storageBucket: "computacionmiguel-54b76.firebasestorage.app",
      messagingSenderId: "563394373625",
      appId: "1:563394373625:web:6927e1368c680dedd43f28",
    ),
  ); 
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestión Inventario',
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}