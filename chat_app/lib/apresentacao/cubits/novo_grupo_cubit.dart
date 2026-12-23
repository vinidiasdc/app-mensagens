import 'package:chat_app/apresentacao/cubits/novo_grupo_estado.dart';
import 'package:chat_app/dominio/contratos/repositorio_conversas.dart';
import 'package:chat_app/dominio/excecoes/excecao_aplicacao.dart';
import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:chat_app/dominio/modelos/usuario.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class NovoGrupoCubit extends Cubit<NovoGrupoEstado> {
  NovoGrupoCubit({required this._repositorio}) : super(const NovoGrupoEstado());

  final RepositorioConversas _repositorio;

  void altereNome(String nome) => emit(state.copie(nome: nome));

  void alterneParticipante(Usuario usuario) {
    final List<Usuario> selecionados = state.estaSelecionado(usuario)
        ? state.selecionados
              .where((Usuario item) => item.id != usuario.id)
              .toList()
        : <Usuario>[...state.selecionados, usuario];

    emit(state.copie(selecionados: selecionados));
  }

  Future<Conversa?> crie() async {
    if (!state.podeCriar) {
      return null;
    }

    emit(state.copie(criando: true, limpeErro: true));

    try {
      final Conversa grupo = await _repositorio.crieGrupo(
        state.nome.trim(),
        state.selecionados.map((Usuario usuario) => usuario.id).toList(),
      );

      if (!isClosed) {
        emit(state.copie(criando: false));
      }

      return grupo;
    } on ExcecaoAplicacao catch (erro) {
      if (!isClosed) {
        emit(state.copie(criando: false, erro: erro.mensagem));
      }

      return null;
    }
  }

  void limpeErro() => emit(state.copie(limpeErro: true));
}
