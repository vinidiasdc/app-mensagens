import 'package:chat_app/dominio/modelos/sessao.dart';

abstract interface class RepositorioAutenticacao {
  Future<Sessao> cadastre({
    required String nomeUsuario,
    required String email,
    required String senha,
  });

  Future<Sessao> entre({required String email, required String senha});

  Future<Sessao> entreComGoogle();

  Future<Sessao?> restaureSessao();

  Future<void> saia();
}
