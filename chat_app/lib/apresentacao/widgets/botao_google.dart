import 'dart:math';

import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:flutter/material.dart';

class BotaoGoogle extends StatelessWidget {
  const BotaoGoogle({
    super.key,
    required this.aoPressionar,
    this.carregando = false,
  });

  final VoidCallback? aoPressionar;
  final bool carregando;

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;

    return Tooltip(
      message: 'Entrar com Google',
      child: Material(
        color: cores.superficie,
        shape: CircleBorder(side: BorderSide(color: cores.borda, width: 1.5)),
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: carregando ? null : aoPressionar,
          child: SizedBox(
            width: 56,
            height: 56,
            child: Center(
              child: carregando
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const CustomPaint(
                      size: Size(24, 24),
                      painter: _PintorLogoGoogle(),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PintorLogoGoogle extends CustomPainter {
  const _PintorLogoGoogle();

  static const Color _azul = Color(0xFF4285F4);
  static const Color _verde = Color(0xFF34A853);
  static const Color _amarelo = Color(0xFFFBBC05);
  static const Color _vermelho = Color(0xFFEA4335);

  double _graus(double valor) => valor * pi / 180;

  @override
  void paint(Canvas tela, Size tamanho) {
    final double espessura = tamanho.width * 0.2;
    final Rect area = Rect.fromLTWH(
      espessura / 2,
      espessura / 2,
      tamanho.width - espessura,
      tamanho.height - espessura,
    );
    Paint pincel(Color cor) => Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = espessura;

    tela.drawArc(area, _graus(0), _graus(45), false, pincel(_azul));
    tela.drawArc(area, _graus(45), _graus(90), false, pincel(_verde));
    tela.drawArc(area, _graus(135), _graus(85), false, pincel(_amarelo));
    tela.drawArc(area, _graus(220), _graus(95), false, pincel(_vermelho));
    tela.drawRect(
      Rect.fromLTWH(
        tamanho.width / 2,
        tamanho.height / 2 - espessura / 2,
        tamanho.width / 2,
        espessura,
      ),
      Paint()..color = _azul,
    );
  }

  @override
  bool shouldRepaint(_PintorLogoGoogle anterior) => false;
}
