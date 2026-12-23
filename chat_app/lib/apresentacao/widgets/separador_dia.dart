import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/utilitarios/formatador_data.dart';
import 'package:flutter/material.dart';

class SeparadorDia extends StatelessWidget {
  const SeparadorDia({super.key, required this.data});

  final DateTime data;

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: cores.superficie,
          borderRadius: BorderRadius.circular(999),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: cores.sombra,
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          formateDia(data),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: cores.textoSuave,
          ),
        ),
      ),
    );
  }
}
