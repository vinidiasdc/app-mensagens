import 'package:chat_app/dominio/enumeradores/tipo_mensagem.dart';
import 'package:chat_app/dominio/modelos/anexo.dart';

class Mensagem {
  const Mensagem({
    required this.id,
    required this.conversaId,
    required this.remetenteId,
    required this.nomeRemetente,
    required this.conteudo,
    required this.criadaEm,
    this.tipo = TipoMensagem.texto,
    this.anexo,
  });

  final String id;
  final String conversaId;
  final String remetenteId;
  final String nomeRemetente;
  final String conteudo;
  final DateTime criadaEm;
  final TipoMensagem tipo;
  final Anexo? anexo;

  bool get ehImagem => tipo == TipoMensagem.imagem && anexo != null;

  factory Mensagem.deJson(Map<String, dynamic> json) {
    final Object? anexo = json['anexo'];

    return Mensagem(
      id: json['id'] as String,
      conversaId: json['conversaId'] as String,
      remetenteId: json['remetenteId'] as String,
      nomeRemetente: json['nomeRemetente'] as String,
      conteudo: json['conteudo'] as String? ?? '',
      criadaEm: DateTime.parse(json['criadaEm'] as String),
      tipo: TipoMensagem.deNumero((json['tipo'] as num?)?.toInt() ?? 0),
      anexo: anexo is Map<String, dynamic> ? Anexo.deJson(anexo) : null,
    );
  }
}
