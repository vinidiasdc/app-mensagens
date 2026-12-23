import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/dominio/constantes/limites.dart';
import 'package:flutter/material.dart';

class ForcaSenha extends StatelessWidget {
  const ForcaSenha({super.key, required this.senha});

  final String senha;

  static const List<String> _rotulos = <String>[
    'Muito fraca',
    'Fraca',
    'Média',
    'Boa',
    'Forte',
  ];

  static int calculePontuacao(String senha) {
    if (senha.isEmpty) {
      return 0;
    }

    int pontos = 0;

    if (senha.length >= Limites.minimoCaracteresSenha) {
      pontos++;
    }

    if (senha.length >= 10) {
      pontos++;
    }

    if (RegExp(r'\d').hasMatch(senha) && RegExp(r'[a-zA-Z]').hasMatch(senha)) {
      pontos++;
    }

    if (RegExp(r'[A-Z]').hasMatch(senha) ||
        RegExp(r'[^a-zA-Z0-9]').hasMatch(senha)) {
      pontos++;
    }

    return pontos;
  }

  @override
  Widget build(BuildContext contexto) {
    if (senha.isEmpty) {
      return const SizedBox.shrink();
    }

    final CoresChat cores = contexto.cores;
    final int pontos = calculePontuacao(senha);
    final Color cor = pontos >= 3
        ? cores.sucesso
        : pontos == 2
        ? const Color(0xFFF59E0B)
        : contexto.esquema.error;

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: List<Widget>.generate(4, (int indice) {
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(right: indice == 3 ? 0 : 5),
                  decoration: BoxDecoration(
                    color: indice < pontos ? cor : cores.borda,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: 6),
          Text(
            'Senha ${_rotulos[pontos].toLowerCase()}',
            style: TextStyle(fontSize: 12, color: cores.textoSuave),
          ),
        ],
      ),
    );
  }
}
