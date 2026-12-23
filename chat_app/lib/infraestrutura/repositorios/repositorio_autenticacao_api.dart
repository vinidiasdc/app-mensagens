import 'package:chat_app/dominio/contratos/repositorio_autenticacao.dart';
import 'package:chat_app/dominio/modelos/sessao.dart';
import 'package:chat_app/infraestrutura/servicos/servico_armazenamento.dart';
import 'package:chat_app/infraestrutura/servicos/servico_google.dart';
import 'package:chat_app/infraestrutura/servicos/servico_http.dart';
import 'package:dio/dio.dart';

class RepositorioAutenticacaoApi implements RepositorioAutenticacao {
  RepositorioAutenticacaoApi({
    required this._servicoHttp,
    required this._servicoArmazenamento,
    required this._servicoGoogle,
  });

  final ServicoHttp _servicoHttp;
  final ServicoArmazenamento _servicoArmazenamento;
  final ServicoGoogle _servicoGoogle;

  @override
  Future<Sessao> cadastre({
    required String nomeUsuario,
    required String email,
    required String senha,
  }) {
    return _autentique('/autenticacao/cadastro', <String, String>{
      'nomeUsuario': nomeUsuario,
      'email': email,
      'senha': senha,
    });
  }

  @override
  Future<Sessao> entre({required String email, required String senha}) {
    return _autentique('/autenticacao/login', <String, String>{
      'email': email,
      'senha': senha,
    });
  }

  @override
  Future<Sessao> entreComGoogle() async {
    final String idToken = await _servicoGoogle.obtenhaIdToken();

    return _autentique('/autenticacao/google', <String, String>{
      'idToken': idToken,
    });
  }

  @override
  Future<Sessao?> restaureSessao() async {
    final Sessao? sessao = await _servicoArmazenamento.obtenhaSessao();

    if (sessao == null) {
      return null;
    }

    if (sessao.expirada) {
      await _servicoArmazenamento.removaSessao();
      return null;
    }

    _servicoHttp.token = sessao.token;

    return sessao;
  }

  @override
  Future<void> saia() async {
    _servicoHttp.token = null;
    await _servicoGoogle.saia();
    await _servicoArmazenamento.removaSessao();
  }

  Future<Sessao> _autentique(String rota, Map<String, String> corpo) async {
    final Sessao sessao = await _servicoHttp.execute<Sessao>((Dio dio) async {
      final Response<Map<String, dynamic>> resposta = await dio
          .post<Map<String, dynamic>>(rota, data: corpo);

      return Sessao.deJson(resposta.data!);
    });

    _servicoHttp.token = sessao.token;
    await _servicoArmazenamento.salveSessao(sessao);

    return sessao;
  }
}
