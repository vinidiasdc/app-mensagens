import 'package:chat_app/dominio/excecoes/excecao_aplicacao.dart';
import 'package:google_sign_in/google_sign_in.dart';

class ServicoGoogle {
  ServicoGoogle({required this._serverClientId});

  final String _serverClientId;
  bool _inicializado = false;

  Future<String> obtenhaIdToken() async {
    if (_serverClientId.isEmpty) {
      throw const ExcecaoAplicacao(
        'Login com Google não configurado. Defina GOOGLE_SERVER_CLIENT_ID no config.dev.json.',
      );
    }

    if (!_inicializado) {
      await GoogleSignIn.instance.initialize(serverClientId: _serverClientId);
      _inicializado = true;
    }

    try {
      final GoogleSignInAccount conta = await GoogleSignIn.instance
          .authenticate();
      final String? idToken = conta.authentication.idToken;

      if (idToken == null) {
        throw const ExcecaoAplicacao(
          'O Google não retornou o token de acesso.',
        );
      }

      return idToken;
    } on GoogleSignInException {
      throw const ExcecaoAplicacao(
        'Login com Google cancelado ou indisponível.',
      );
    }
  }

  Future<void> saia() async {
    if (_inicializado) {
      await GoogleSignIn.instance.signOut();
    }
  }
}
