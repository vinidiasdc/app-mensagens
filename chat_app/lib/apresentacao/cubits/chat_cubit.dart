import 'dart:async';

import 'package:chat_app/apresentacao/cubits/chat_estado.dart';
import 'package:chat_app/dominio/constantes/limites.dart';
import 'package:chat_app/dominio/contratos/repositorio_anexos.dart';
import 'package:chat_app/dominio/contratos/repositorio_conversas.dart';
import 'package:chat_app/dominio/contratos/servico_arquivos_locais.dart';
import 'package:chat_app/dominio/contratos/servico_chat.dart';
import 'package:chat_app/dominio/enumeradores/origem_anexo.dart';
import 'package:chat_app/dominio/excecoes/excecao_aplicacao.dart';
import 'package:chat_app/dominio/modelos/anexo.dart';
import 'package:chat_app/dominio/modelos/arquivo_selecionado.dart';
import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:chat_app/dominio/modelos/mensagem.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChatCubit extends Cubit<ChatEstado> {
  ChatCubit({
    required this.conversa,
    required this.usuarioId,
    required this._repositorio,
    required this._repositorioAnexos,
    required this._servicoArquivos,
    required ServicoChat servicoChat,
  }) : _servicoChat = servicoChat,
       super(ChatEstado(conectado: servicoChat.conectado)) {
    _assinaturaMensagens = servicoChat.mensagens
        .where((Mensagem mensagem) => mensagem.conversaId == conversa.id)
        .listen(_aoReceberMensagem);
    _assinaturaConexao = servicoChat.estadoConexao.listen(_aoMudarConexao);
    carregue();
  }

  static const int _tamanhoPagina = 50;

  final Conversa conversa;
  final String usuarioId;
  final RepositorioConversas _repositorio;
  final RepositorioAnexos _repositorioAnexos;
  final ServicoArquivosLocais _servicoArquivos;
  int _proximoEnvio = 0;
  final ServicoChat _servicoChat;
  late final StreamSubscription<Mensagem> _assinaturaMensagens;
  late final StreamSubscription<bool> _assinaturaConexao;

  bool ehMinha(Mensagem mensagem) => mensagem.remetenteId == usuarioId;

  Future<void> carregue() async {
    try {
      final List<Mensagem> recentes = await _repositorio.listeMensagens(
        conversa.id,
        limite: _tamanhoPagina,
      );

      if (isClosed) {
        return;
      }

      emit(
        state.copie(
          mensagens: _mescle(state.mensagens, recentes),
          carregando: false,
          temMais: recentes.length >= _tamanhoPagina,
          limpeErro: true,
        ),
      );
    } on ExcecaoAplicacao catch (erro) {
      if (!isClosed) {
        emit(state.copie(carregando: false, erro: erro.mensagem));
      }
    }
  }

  Future<void> carregueAnteriores() async {
    if (state.carregandoAnteriores ||
        !state.temMais ||
        state.mensagens.isEmpty) {
      return;
    }

    emit(state.copie(carregandoAnteriores: true));

    try {
      final List<Mensagem> anteriores = await _repositorio.listeMensagens(
        conversa.id,
        antes: state.mensagens.first.criadaEm,
        limite: _tamanhoPagina,
      );

      if (isClosed) {
        return;
      }

      emit(
        state.copie(
          mensagens: _mescle(state.mensagens, anteriores),
          carregandoAnteriores: false,
          temMais: anteriores.length >= _tamanhoPagina,
        ),
      );
    } on ExcecaoAplicacao catch (erro) {
      if (!isClosed) {
        emit(state.copie(carregandoAnteriores: false, erro: erro.mensagem));
      }
    }
  }

  Future<bool> envie(String texto) async {
    final String conteudo = texto.trim();

    if (conteudo.isEmpty) {
      return false;
    }

    if (conteudo.length > Limites.maximoCaracteresMensagem) {
      emit(
        state.copie(
          erro:
              'A mensagem passou de ${Limites.maximoCaracteresMensagem} caracteres.',
        ),
      );
      return false;
    }

    try {
      await _servicoChat.envie(conversa.id, conteudo);

      return true;
    } on ExcecaoAplicacao catch (erro) {
      if (!isClosed) {
        emit(state.copie(erro: erro.mensagem));
      }

      return false;
    }
  }

  Future<ArquivoSelecionado?> selecioneAnexo(OrigemAnexo origem) async {
    try {
      final ArquivoSelecionado? arquivo = await _servicoArquivos.selecione(
        origem,
      );

      if (arquivo == null || isClosed) {
        return null;
      }

      final String? problema = _verifiqueTamanho(arquivo);

      if (problema != null) {
        emit(state.copie(erro: problema));
        return null;
      }

      return arquivo;
    } on ExcecaoAplicacao catch (erro) {
      if (!isClosed) {
        emit(state.copie(erro: erro.mensagem));
      }

      return null;
    }
  }

  Future<void> envieAnexo(ArquivoSelecionado arquivo, {String? legenda}) async {
    final String? problema = _verifiqueTamanho(arquivo);

    if (problema != null) {
      emit(state.copie(erro: problema));
      return;
    }

    final String texto = (legenda ?? '').trim();

    if (texto.length > Limites.maximoCaracteresMensagem) {
      emit(
        state.copie(
          erro:
              'A legenda passou de ${Limites.maximoCaracteresMensagem} caracteres.',
        ),
      );
      return;
    }

    final EnvioAnexo envio = EnvioAnexo(
      id: 'envio-${_proximoEnvio++}',
      nome: arquivo.nome,
      ehImagem: arquivo.ehImagem,
    );
    emit(state.copie(envios: <EnvioAnexo>[...state.envios, envio]));

    try {
      final Mensagem mensagem = await _repositorioAnexos.envie(
        conversa.id,
        arquivo,
        legenda: texto.isEmpty ? null : texto,
        aoProgredir: (double progresso) => _atualizeEnvio(envio.id, progresso),
      );

      if (!isClosed) {
        emit(
          state.copie(
            mensagens: _mescle(state.mensagens, <Mensagem>[mensagem]),
            envios: _removaEnvio(envio.id),
          ),
        );
      }
    } on ExcecaoAplicacao catch (erro) {
      if (!isClosed) {
        emit(state.copie(envios: _removaEnvio(envio.id), erro: erro.mensagem));
      }
    }
  }

  Future<String?> obtenhaArquivo(Anexo anexo) async {
    try {
      return await _repositorioAnexos.baixe(anexo);
    } on ExcecaoAplicacao {
      return null;
    }
  }

  Future<void> abraAnexo(Anexo anexo) async {
    try {
      final String caminho = await _repositorioAnexos.baixe(anexo);
      await _servicoArquivos.abra(caminho, anexo.tipoArquivo);
    } on ExcecaoAplicacao catch (erro) {
      if (!isClosed) {
        emit(state.copie(erro: erro.mensagem));
      }
    }
  }

  void limpeErro() => emit(state.copie(limpeErro: true));

  String? _verifiqueTamanho(ArquivoSelecionado arquivo) {
    if (arquivo.tamanhoBytes <= 0) {
      return 'O arquivo está vazio.';
    }

    if (arquivo.ehImagem && arquivo.tamanhoBytes > Limites.maximoBytesImagem) {
      return 'A imagem deve ter no máximo ${Limites.maximoBytesImagem ~/ (1024 * 1024)} MB.';
    }

    if (arquivo.tamanhoBytes > Limites.maximoBytesArquivo) {
      return 'O arquivo deve ter no máximo ${Limites.maximoBytesArquivo ~/ (1024 * 1024)} MB.';
    }

    return null;
  }

  void _atualizeEnvio(String id, double progresso) {
    if (isClosed) {
      return;
    }

    emit(
      state.copie(
        envios: state.envios
            .map(
              (EnvioAnexo envio) =>
                  envio.id == id ? envio.copie(progresso: progresso) : envio,
            )
            .toList(),
      ),
    );
  }

  List<EnvioAnexo> _removaEnvio(String id) {
    return state.envios.where((EnvioAnexo envio) => envio.id != id).toList();
  }

  void _aoReceberMensagem(Mensagem mensagem) {
    emit(
      state.copie(mensagens: _mescle(state.mensagens, <Mensagem>[mensagem])),
    );
  }

  void _aoMudarConexao(bool conectado) {
    emit(state.copie(conectado: conectado));

    if (conectado && !state.carregando) {
      carregue();
    }
  }

  List<Mensagem> _mescle(List<Mensagem> atuais, List<Mensagem> novas) {
    final Map<String, Mensagem> porId = <String, Mensagem>{
      for (final Mensagem mensagem in atuais) mensagem.id: mensagem,
      for (final Mensagem mensagem in novas) mensagem.id: mensagem,
    };
    final List<Mensagem> lista = porId.values.toList();
    lista.sort((Mensagem a, Mensagem b) => a.criadaEm.compareTo(b.criadaEm));

    return lista;
  }

  @override
  Future<void> close() async {
    await _assinaturaMensagens.cancel();
    await _assinaturaConexao.cancel();

    return super.close();
  }
}
