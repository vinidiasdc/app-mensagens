import 'package:chat_app/apresentacao/utilitarios/texto.dart';
import 'package:flutter/material.dart';

class AvatarUsuario extends StatelessWidget {
  const AvatarUsuario({
    super.key,
    required this.nome,
    required this.semente,
    this.tamanho = 48,
    this.ehGrupo = false,
  });

  static const List<List<Color>> _gradientes = <List<Color>>[
    <Color>[Color(0xFFFF8A65), Color(0xFFF4511E)],
    <Color>[Color(0xFF4FC3F7), Color(0xFF0288D1)],
    <Color>[Color(0xFF81C784), Color(0xFF2E7D32)],
    <Color>[Color(0xFFF06292), Color(0xFFC2185B)],
    <Color>[Color(0xFFFFD54F), Color(0xFFF9A825)],
    <Color>[Color(0xFF7986CB), Color(0xFF3949AB)],
    <Color>[Color(0xFF4DB6AC), Color(0xFF00796B)],
  ];

  final String nome;
  final String semente;
  final double tamanho;
  final bool ehGrupo;

  static const List<Color> _destaquesClaros = <Color>[
    Color(0xFFD84315),
    Color(0xFF0277BD),
    Color(0xFF2E7D32),
    Color(0xFFC2185B),
    Color(0xFF9A6700),
    Color(0xFF3949AB),
    Color(0xFF00796B),
  ];

  static Color obtenhaCorDestaque(String semente, Brightness brilho) {
    final int indice = _indice(semente);

    return brilho == Brightness.dark
        ? _gradientes[indice].first
        : _destaquesClaros[indice];
  }

  static int _indice(String semente) {
    final int soma = semente.codeUnits.fold(
      0,
      (int total, int codigo) => total + codigo,
    );

    return soma % _gradientes.length;
  }

  @override
  Widget build(BuildContext contexto) {
    final List<Color> cores = _gradientes[_indice(semente)];

    return Container(
      width: tamanho,
      height: tamanho,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: cores,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        shape: ehGrupo ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: ehGrupo ? BorderRadius.circular(tamanho * 0.32) : null,
      ),
      child: ehGrupo
          ? Icon(
              Icons.people_alt_outlined,
              color: Colors.white,
              size: tamanho * 0.46,
            )
          : Text(
              obtenhaIniciais(nome),
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: tamanho * 0.34,
              ),
            ),
    );
  }
}
