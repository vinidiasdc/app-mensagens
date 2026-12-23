import 'dart:io';

import 'package:flutter/material.dart';

class TelaImagem extends StatelessWidget {
  const TelaImagem({super.key, required this.caminho, required this.titulo});

  final String caminho;
  final String titulo;

  static Future<void> abra(
    BuildContext contexto,
    String caminho,
    String titulo,
  ) {
    return Navigator.of(contexto).push(
      MaterialPageRoute<void>(
        builder: (BuildContext contextoRota) =>
            TelaImagem(caminho: caminho, titulo: titulo),
      ),
    );
  }

  @override
  Widget build(BuildContext contexto) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          titulo,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      ),
      body: InteractiveViewer(
        minScale: 1,
        maxScale: 5,
        child: Center(child: Image.file(File(caminho), fit: BoxFit.contain)),
      ),
    );
  }
}
