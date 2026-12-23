import 'package:flutter/material.dart';

class BotaoCarregando extends StatelessWidget {
  const BotaoCarregando({
    super.key,
    required this.texto,
    required this.aoPressionar,
    this.carregando = false,
  });

  final String texto;
  final VoidCallback? aoPressionar;
  final bool carregando;

  @override
  Widget build(BuildContext contexto) {
    return FilledButton(
      onPressed: carregando ? null : aoPressionar,
      child: carregando
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: Colors.white,
              ),
            )
          : Text(texto),
    );
  }
}
