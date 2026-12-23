import 'package:chat_app/dominio/modelos/usuario.dart';

class BuscaUsuariosEstado {
  const BuscaUsuariosEstado({
    this.usuarios = const <Usuario>[],
    this.carregando = false,
    this.buscou = false,
    this.erro,
  });

  final List<Usuario> usuarios;
  final bool carregando;
  final bool buscou;
  final String? erro;
}
