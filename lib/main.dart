
import 'package:flutter/material.dart';
import 'screens/consulta_paises_screen.dart';

void main() {
  runApp(const MiAplicacion());
}

class MiAplicacion extends StatelessWidget {
  const MiAplicacion({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'World Countries',

      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF7654C8),
        scaffoldBackgroundColor: const Color(0xFFF5F3FF),
      ),

      home: const ConsultaPaisesScreen(),
    );
  }
}
