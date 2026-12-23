import 'package:chat_app/dominio/excecoes/excecao_aplicacao.dart';
import 'package:dio/dio.dart';

class ServicoHttp {
  ServicoHttp({required String urlBase})
    : dio = Dio(
        BaseOptions(
          baseUrl: urlBase,
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          contentType: Headers.jsonContentType,
        ),
      ) {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest:
            (RequestOptions requisicao, RequestInterceptorHandler manipulador) {
              final String? tokenAtual = token;

              if (tokenAtual != null) {
                requisicao.headers['Authorization'] = 'Bearer $tokenAtual';
              }

              manipulador.next(requisicao);
            },
        onError: (DioException erro, ErrorInterceptorHandler manipulador) {
          final bool tinhaSessao = token != null;

          if (erro.response?.statusCode == 401 && tinhaSessao) {
            token = null;
            aoSessaoExpirar?.call();
          }

          manipulador.next(erro);
        },
      ),
    );
  }

  final Dio dio;
  String? token;
  void Function()? aoSessaoExpirar;

  Future<T> execute<T>(Future<T> Function(Dio dio) acao) async {
    try {
      return await acao(dio);
    } on DioException catch (erro) {
      throw _convertaErro(erro);
    }
  }

  ExcecaoAplicacao _convertaErro(DioException erro) {
    final Object? dados = erro.response?.data;

    if (dados is Map<String, dynamic>) {
      final Object? erros = dados['erros'];

      if (erros is List<dynamic> && erros.isNotEmpty) {
        return ExcecaoAplicacao(
          erros.map((dynamic item) => item.toString()).join('\n'),
        );
      }
    }

    return switch (erro.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.connectionError => const ExcecaoAplicacao(
        'Não foi possível conectar ao servidor.',
      ),
      _ => const ExcecaoAplicacao('Ocorreu um erro inesperado.'),
    };
  }
}
