import 'dart:async';

import 'package:chat_app/apresentacao/cubits/conversas_estado.dart';
import 'package:chat_app/dominio/contratos/repositorio_conversas.dart';
import 'package:chat_app/dominio/contratos/servico_chat.dart';
import 'package:chat_app/dominio/excecoes/excecao_aplicacao.dart';
import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:chat_app/dominio/modelos/mensagem.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ConversasCubit extends Cubit<ConversasEstado> {
  ConversasCubit({required this._repositorio, required ServicoChat servicoChat})
    : super(const ConversasInicial()) {
    _assinaturaMensagens = servicoChat.mensagens.listen(_aoReceberMensagem);
    _assinaturaAtualizacoes = servicoChat.conversasAtualizadas.listen(
      (String conversaId) => recarregue(),
    );
    _assinaturaConexao = servicoChat.estadoConexao
        .where((bool conectado) => conectado)
        .listen((bool conectado) => recarregue());
  }

  final RepositorioConversas _repositorio;
  late final StreamSubscription<Mensagem> _assinaturaMensagens;
  late final StreamSubscription<String> _assinaturaAtualizacoes;
  late final StreamSubscription<bool> _assinaturaConexao;
  String? _usuarioId;
  String? _conversaAberta;

  Future<void> carregue(String usuarioId) async {
    _usuarioId = usuarioId;
    emit(const ConversasCarregando());

    try {
      final List<Conversa> conversas = await _repositorio.liste();

      if (!isClosed) {
        emit(ConversasCarregadas(conversas: conversas));
      }
    } on ExcecaoAplicacao catch (erro) {
      if (!isClosed) {
        emit(ConversasFalha(erro.mensagem));
      }
    }
  }

  Future<void> recarregue() async {
    final ConversasEstado atual = state;

    if (atual is! ConversasCarregadas) {
      return;
    }

    try {
      final List<Conversa> recebidas = await _repositorio.liste();
      final ConversasEstado depois = state;

      if (isClosed || depois is! ConversasCarregadas) {
        return;
      }

      emit(
        depois.copie(conversas: _preserveNaoLidas(depois.conversas, recebidas)),
      );
    } on ExcecaoAplicacao {
      return;
    }
  }

  void limpe() {
    _usuarioId = null;
    _conversaAberta = null;
    emit(const ConversasInicial());
  }

  void altereFiltro(FiltroConversas filtro) {
    final ConversasEstado atual = state;

    if (atual is ConversasCarregadas) {
      emit(atual.copie(filtro: filtro));
    }
  }

  void altereTermo(String termo) {
    final ConversasEstado atual = state;

    if (atual is ConversasCarregadas) {
      emit(atual.copie(termo: termo));
    }
  }

  void abra(String conversaId) {
    _conversaAberta = conversaId;
    _altereConversa(
      conversaId,
      (Conversa conversa) => conversa.copie(naoLidas: 0),
    );
  }

  void feche(String conversaId) {
    if (_conversaAberta == conversaId) {
      _conversaAberta = null;
    }
  }

  void _aoReceberMensagem(Mensagem mensagem) {
    final ConversasEstado atual = state;

    if (atual is! ConversasCarregadas) {
      return;
    }

    final int indice = atual.conversas.indexWhere(
      (Conversa conversa) => conversa.id == mensagem.conversaId,
    );

    if (indice < 0) {
      recarregue();
      return;
    }

    final bool contaComoNaoLida =
        mensagem.remetenteId != _usuarioId &&
        mensagem.conversaId != _conversaAberta;
    final List<Conversa> lista = List<Conversa>.of(atual.conversas);
    final Conversa anterior = lista.removeAt(indice);
    lista.insert(
      0,
      anterior.copie(
        ultimaMensagem: mensagem,
        naoLidas: contaComoNaoLida ? anterior.naoLidas + 1 : anterior.naoLidas,
      ),
    );

    emit(atual.copie(conversas: lista));
  }

  void _altereConversa(
    String conversaId,
    Conversa Function(Conversa conversa) alteracao,
  ) {
    final ConversasEstado atual = state;

    if (atual is! ConversasCarregadas) {
      return;
    }

    emit(
      atual.copie(
        conversas: atual.conversas
            .map(
              (Conversa conversa) =>
                  conversa.id == conversaId ? alteracao(conversa) : conversa,
            )
            .toList(),
      ),
    );
  }

  List<Conversa> _preserveNaoLidas(
    List<Conversa> atuais,
    List<Conversa> recebidas,
  ) {
    final Map<String, int> naoLidasAtuais = <String, int>{
      for (final Conversa conversa in atuais) conversa.id: conversa.naoLidas,
    };

    return recebidas.map((Conversa conversa) {
      if (conversa.id == _conversaAberta) {
        return conversa.copie(naoLidas: 0);
      }

      final int locais = naoLidasAtuais[conversa.id] ?? 0;

      return locais > conversa.naoLidas
          ? conversa.copie(naoLidas: locais)
          : conversa;
    }).toList();
  }

  @override
  Future<void> close() async {
    await _assinaturaMensagens.cancel();
    await _assinaturaAtualizacoes.cancel();
    await _assinaturaConexao.cancel();

    return super.close();
  }
}
