import 'package:chat_app/dominio/enumeradores/tipo_conversa.dart';
import 'package:chat_app/dominio/modelos/mensagem.dart';

class Conversa {
  const Conversa({
    required this.id,
    required this.tipo,
    required this.nome,
    required this.criadoPor,
    this.interlocutorId,
    this.ultimaMensagem,
    this.naoLidas = 0,
  });

  final String id;
  final TipoConversa tipo;
  final String nome;
  final String criadoPor;
  final String? interlocutorId;
  final Mensagem? ultimaMensagem;
  final int naoLidas;

  bool get ehGrupo => tipo == TipoConversa.grupo;

  DateTime? get ultimaAtividade => ultimaMensagem?.criadaEm;

  Conversa copie({Mensagem? ultimaMensagem, int? naoLidas}) {
    return Conversa(
      id: id,
      tipo: tipo,
      nome: nome,
      criadoPor: criadoPor,
      interlocutorId: interlocutorId,
      ultimaMensagem: ultimaMensagem ?? this.ultimaMensagem,
      naoLidas: naoLidas ?? this.naoLidas,
    );
  }

  factory Conversa.deJson(Map<String, dynamic> json) {
    final Object? ultima = json['ultimaMensagem'];

    return Conversa(
      id: json['id'] as String,
      tipo: TipoConversa.deNumero(json['tipo'] as int),
      nome: json['nome'] as String,
      criadoPor: json['criadoPor'] as String,
      interlocutorId: json['interlocutorId'] as String?,
      ultimaMensagem: ultima == null
          ? null
          : Mensagem.deJson(ultima as Map<String, dynamic>),
    );
  }
}
