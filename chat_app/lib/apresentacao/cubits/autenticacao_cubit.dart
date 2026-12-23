import 'package:chat_app/apresentacao/cubits/autenticacao_estado.dart';
import 'package:chat_app/dominio/contratos/repositorio_autenticacao.dart';
import 'package:chat_app/dominio/contratos/servico_chat.dart';
import 'package:chat_app/dominio/excecoes/excecao_aplicacao.dart';
import 'package:chat_app/dominio/modelos/sessao.dart';
import 'package:chat_app/dominio/modelos/usuario.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AutenticacaoCubit extends Cubit<AutenticacaoEstado> {
  AutenticacaoCubit({required this._repositorio, required this._servicoChat})
    : super(const AutenticacaoInicial());

  final RepositorioAutenticacao _repositorio;
  final ServicoChat _servicoChat;

  Usuario? get usuario {
    final AutenticacaoEstado atual = state;

    return atual is AutenticacaoAutenticada ? atual.sessao.usuario : null;
  }

  String? get usuarioId => usuario?.id;

  Future<void> inicie() async {
    final Sessao? sessao = await _repositorio.restaureSessao();

    if (sessao == null) {
      emit(const AutenticacaoNaoAutenticada());
      return;
    }

    await _ative(sessao);
  }

  Future<void> entre(String email, String senha) {
    return _autentique(() => _repositorio.entre(email: email, senha: senha));
  }

  Future<void> cadastre(String nomeUsuario, String email, String senha) {
    return _autentique(
      () => _repositorio.cadastre(
        nomeUsuario: nomeUsuario,
        email: email,
        senha: senha,
      ),
    );
  }

  Future<void> entreComGoogle() {
    return _autentique(_repositorio.entreComGoogle, comGoogle: true);
  }

  Future<void> saia() async {
    await _encerre();
    emit(const AutenticacaoNaoAutenticada());
  }

  Future<void> expire() async {
    if (state is! AutenticacaoAutenticada) {
      return;
    }

    await _encerre();
    emit(
      const AutenticacaoNaoAutenticada(
        mensagem: 'Sua sessão expirou. Entre novamente.',
      ),
    );
  }

  Future<void> _autentique(
    Future<Sessao> Function() acao, {
    bool comGoogle = false,
  }) async {
    emit(AutenticacaoCarregando(comGoogle: comGoogle));

    try {
      final Sessao sessao = await acao();
      await _ative(sessao);
    } on ExcecaoAplicacao catch (erro) {
      emit(AutenticacaoFalha(erro.mensagem));
    } on Object {
      emit(const AutenticacaoFalha('Ocorreu um erro inesperado.'));
    }
  }

  Future<void> _ative(Sessao sessao) async {
    await _servicoChat.conecte(sessao.token);
    emit(AutenticacaoAutenticada(sessao));
  }

  Future<void> _encerre() async {
    await _servicoChat.desconecte();
    await _repositorio.saia();
  }
}
