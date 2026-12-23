import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:chat_app/dominio/modelos/membro.dart';
import 'package:chat_app/dominio/modelos/mensagem.dart';
import 'package:chat_app/dominio/modelos/usuario.dart';

abstract interface class RepositorioConversas {
  Future<List<Usuario>> busqueUsuarios(String termo);

  Future<List<Conversa>> liste();

  Future<Conversa> abraPrivada(String destinatarioId);

  Future<Conversa> crieGrupo(String nome, List<String> participantes);

  Future<List<Mensagem>> listeMensagens(
    String conversaId, {
    DateTime? antes,
    int limite = 50,
  });

  Future<List<Membro>> listeMembros(String conversaId);

  Future<void> adicioneMembro(String conversaId, String usuarioId);

  Future<void> removaMembro(String conversaId, String usuarioId);
}
