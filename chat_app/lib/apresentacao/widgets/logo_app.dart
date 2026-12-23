import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:flutter/material.dart';

class LogoApp extends StatelessWidget {
  const LogoApp({super.key, this.tamanho = 64, this.translucido = false});

  final double tamanho;
  final bool translucido;

  @override
  Widget build(BuildContext contexto) {
    final Color preenchimento = contexto.cores.preenchimento;

    return Container(
      width: tamanho,
      height: tamanho,
      decoration: BoxDecoration(
        color: translucido
            ? Colors.white.withValues(alpha: 0.18)
            : preenchimento,
        borderRadius: BorderRadius.circular(tamanho * 0.31),
        boxShadow: translucido
            ? null
            : <BoxShadow>[
                BoxShadow(
                  color: preenchimento.withValues(alpha: 0.45),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                  spreadRadius: -8,
                ),
              ],
      ),
      child: Icon(
        Icons.chat_bubble_outline_rounded,
        color: Colors.white,
        size: tamanho * 0.5,
      ),
    );
  }
}
