import 'dart:async';

import 'package:chat_app/dominio/contratos/servico_chat.dart';
import 'package:chat_app/dominio/excecoes/excecao_aplicacao.dart';
import 'package:chat_app/dominio/modelos/mensagem.dart';
import 'package:signalr_netcore/signalr_client.dart';

class ServicoChatSignalR implements ServicoChat {
  ServicoChatSignalR({required this._urlBase});

  static const Duration _intervaloReconexao = Duration(seconds: 15);
  static const String _metodoEnviar = 'EnviarMensagem';
  static const String _eventoMensagem = 'ReceberMensagem';
  static const String _eventoConversa = 'ConversaAtualizada';

  final String _urlBase;
  final StreamController<Mensagem> _mensagens =
      StreamController<Mensagem>.broadcast();
  final StreamController<String> _conversasAtualizadas =
      StreamController<String>.broadcast();
  final StreamController<bool> _conexao = StreamController<bool>.broadcast();

  HubConnection? _hub;
  Timer? _temporizador;
  String? _token;
  bool _desejaConectar = false;

  @override
  Stream<Mensagem> get mensagens => _mensagens.stream;

  @override
  Stream<String> get conversasAtualizadas => _conversasAtualizadas.stream;

  @override
  Stream<bool> get estadoConexao => _conexao.stream;

  @override
  bool get conectado => _hub?.state == HubConnectionState.Connected;

  @override
  Future<void> conecte(String token) async {
    await desconecte();
    _token = token;
    _desejaConectar = true;
    _hub = _construaHub();
    await _inicie();
  }

  @override
  Future<void> desconecte() async {
    _desejaConectar = false;
    _temporizador?.cancel();
    _temporizador = null;
    _token = null;

    final HubConnection? hub = _hub;
    _hub = null;

    if (hub != null) {
      try {
        await hub.stop();
      } on Object {
        _conexao.add(false);
      }
    }

    _conexao.add(false);
  }

  @override
  Future<void> envie(String conversaId, String texto) async {
    final HubConnection? hub = _hub;

    if (hub == null || hub.state != HubConnectionState.Connected) {
      throw const ExcecaoAplicacao(
        'Sem conexão com o servidor. Tentando reconectar...',
      );
    }

    try {
      await hub.invoke(
        _metodoEnviar,
        args: <Object>[
          <String, String>{'conversaId': conversaId, 'texto': texto},
        ],
      );
    } on Object catch (erro) {
      throw ExcecaoAplicacao(_obtenhaMensagemErro(erro));
    }
  }

  String _obtenhaMensagemErro(Object erro) {
    const String marcador = 'HubException: ';
    final String texto = erro.toString();
    final int posicao = texto.lastIndexOf(marcador);

    if (posicao < 0) {
      return 'Não foi possível enviar a mensagem. Tente novamente.';
    }

    return texto.substring(posicao + marcador.length).trim();
  }

  HubConnection _construaHub() {
    final HubConnection hub = HubConnectionBuilder()
        .withUrl(
          '$_urlBase/chat',
          options: HttpConnectionOptions(
            accessTokenFactory: () async => _token ?? '',
          ),
        )
        .withAutomaticReconnect(retryDelays: <int>[0, 2000, 5000, 10000, 30000])
        .build();

    hub.on(_eventoMensagem, _aoReceberMensagem);
    hub.on(_eventoConversa, _aoAtualizarConversa);
    hub.onreconnecting(({Exception? error}) => _conexao.add(false));
    hub.onreconnected(({String? connectionId}) => _conexao.add(true));
    hub.onclose(({Exception? error}) {
      _conexao.add(false);
      _agendeReconexao();
    });

    return hub;
  }

  Future<void> _inicie() async {
    final HubConnection? hub = _hub;

    if (hub == null || !_desejaConectar) {
      return;
    }

    try {
      await hub.start();
      _conexao.add(true);
    } on Object {
      _conexao.add(false);
      _agendeReconexao();
    }
  }

  void _agendeReconexao() {
    if (!_desejaConectar) {
      return;
    }

    _temporizador?.cancel();
    _temporizador = Timer(_intervaloReconexao, _inicie);
  }

  Map<String, dynamic>? _obtenhaPrimeiroObjeto(List<Object?>? argumentos) {
    if (argumentos == null || argumentos.isEmpty) {
      return null;
    }

    final Object? bruto = argumentos.first;

    return bruto is Map ? Map<String, dynamic>.from(bruto) : null;
  }

  void _aoReceberMensagem(List<Object?>? argumentos) {
    final Map<String, dynamic>? json = _obtenhaPrimeiroObjeto(argumentos);

    if (json != null) {
      _mensagens.add(Mensagem.deJson(json));
    }
  }

  void _aoAtualizarConversa(List<Object?>? argumentos) {
    if (argumentos == null || argumentos.isEmpty) {
      return;
    }

    _conversasAtualizadas.add(argumentos.first.toString());
  }
}
