import 'package:flutter/material.dart';

class SquelettePrincipal extends StatelessWidget {
  const SquelettePrincipal({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ClimaSun')),
      body: const Center(child: Text('Bienvenue dans ClimaSun')),
    );
  }
}