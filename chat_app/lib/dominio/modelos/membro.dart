import 'package:chat_app/dominio/enumeradores/funcao_membro.dart';

class Membro {
  const Membro({
    required this.usuarioId,
    required this.nomeUsuario,
    required this.nomeExibicao,
    required this.funcao,
  });

  final String usuarioId;
  final String nomeUsuario;
  final String nomeExibicao;
  final FuncaoMembro funcao;

  factory Membro.deJson(Map<String, dynamic> json) {
    return Membro(
      usuarioId: json['usuarioId'] as String,
      nomeUsuario: json['nomeUsuario'] as String,
      nomeExibicao: json['nomeExibicao'] as String,
      funcao: FuncaoMembro.deNumero(json['funcao'] as int),
    );
  }
}
