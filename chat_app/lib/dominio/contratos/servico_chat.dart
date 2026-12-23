import 'package:chat_app/dominio/modelos/mensagem.dart';

abstract interface class ServicoChat {
  Stream<Mensagem> get mensagens;

  Stream<String> get conversasAtualizadas;

  Stream<bool> get estadoConexao;

  bool get conectado;

  Future<void> conecte(String token);

  Future<void> desconecte();

  Future<void> envie(String conversaId, String texto);
}
