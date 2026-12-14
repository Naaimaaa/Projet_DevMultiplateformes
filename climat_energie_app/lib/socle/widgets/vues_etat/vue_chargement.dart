import 'package:flutter/material.dart';

class VueChargement extends StatelessWidget {
  final String message;

  const VueChargement({
    super.key,
    this.message = 'Récupération des données...',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}