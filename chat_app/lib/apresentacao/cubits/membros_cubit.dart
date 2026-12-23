import 'package:chat_app/apresentacao/cubits/membros_estado.dart';
import 'package:chat_app/dominio/contratos/repositorio_conversas.dart';
import 'package:chat_app/dominio/excecoes/excecao_aplicacao.dart';
import 'package:chat_app/dominio/modelos/membro.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MembrosCubit extends Cubit<MembrosEstado> {
  MembrosCubit({required this.conversaId, required this._repositorio})
    : super(const MembrosEstado()) {
    carregue();
  }

  final String conversaId;
  final RepositorioConversas _repositorio;

  Future<void> carregue() async {
    try {
      final List<Membro> membros = await _repositorio.listeMembros(conversaId);

      if (!isClosed) {
        emit(state.copie(membros: membros, carregando: false, limpeErro: true));
      }
    } on ExcecaoAplicacao catch (erro) {
      if (!isClosed) {
        emit(state.copie(carregando: false, erro: erro.mensagem));
      }
    }
  }

  Future<void> adicione(String usuarioId) {
    return _altere(() => _repositorio.adicioneMembro(conversaId, usuarioId));
  }

  Future<void> remova(String usuarioId) {
    return _altere(() => _repositorio.removaMembro(conversaId, usuarioId));
  }

  void limpeErro() => emit(state.copie(limpeErro: true));

  Future<void> _altere(Future<void> Function() acao) async {
    try {
      await acao();
      await carregue();
    } on ExcecaoAplicacao catch (erro) {
      if (!isClosed) {
        emit(state.copie(erro: erro.mensagem));
      }
    }
  }
}
