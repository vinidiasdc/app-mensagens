import 'package:chat_app/dominio/constantes/limites.dart';
import 'package:chat_app/dominio/modelos/usuario.dart';

class NovoGrupoEstado {
  const NovoGrupoEstado({
    this.nome = '',
    this.selecionados = const <Usuario>[],
    this.criando = false,
    this.erro,
  });

  final String nome;
  final List<Usuario> selecionados;
  final bool criando;
  final String? erro;

  bool get podeCriar =>
      !criando &&
      nome.trim().isNotEmpty &&
      nome.trim().length <= Limites.maximoCaracteresNomeGrupo &&
      selecionados.isNotEmpty;

  bool estaSelecionado(Usuario usuario) =>
      selecionados.any((Usuario selecionado) => selecionado.id == usuario.id);

  NovoGrupoEstado copie({
    String? nome,
    List<Usuario>? selecionados,
    bool? criando,
    String? erro,
    bool limpeErro = false,
  }) {
    return NovoGrupoEstado(
      nome: nome ?? this.nome,
      selecionados: selecionados ?? this.selecionados,
      criando: criando ?? this.criando,
      erro: limpeErro ? null : (erro ?? this.erro),
    );
  }
}
