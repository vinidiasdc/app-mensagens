import 'dart:io';

import 'package:chat_app/dominio/contratos/repositorio_anexos.dart';
import 'package:chat_app/dominio/excecoes/excecao_aplicacao.dart';
import 'package:chat_app/dominio/modelos/anexo.dart';
import 'package:chat_app/dominio/modelos/arquivo_selecionado.dart';
import 'package:chat_app/dominio/modelos/mensagem.dart';
import 'package:chat_app/infraestrutura/servicos/servico_http.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

class RepositorioAnexosApi implements RepositorioAnexos {
  RepositorioAnexosApi({required this._servicoHttp});

  static const Duration _tempoLimiteTransferencia = Duration(minutes: 5);

  final ServicoHttp _servicoHttp;
  final Map<String, Future<String>> _downloads = <String, Future<String>>{};

  @override
  Future<Mensagem> envie(
    String conversaId,
    ArquivoSelecionado arquivo, {
    String? legenda,
    void Function(double progresso)? aoProgredir,
  }) {
    return _servicoHttp.execute<Mensagem>((Dio dio) async {
      final FormData formulario = FormData.fromMap(<String, dynamic>{
        'arquivo': MultipartFile.fromStream(
          arquivo.abraLeitura,
          arquivo.tamanhoBytes,
          filename: arquivo.nome,
          contentType: DioMediaType.parse(arquivo.tipoArquivo),
        ),
        if (legenda != null && legenda.trim().isNotEmpty) 'legenda': legenda,
      });

      final Response<Map<String, dynamic>> resposta = await dio
          .post<Map<String, dynamic>>(
            '/conversas/$conversaId/anexos',
            data: formulario,
            options: Options(
              sendTimeout: _tempoLimiteTransferencia,
              receiveTimeout: _tempoLimiteTransferencia,
            ),
            onSendProgress: (int enviados, int total) {
              if (total > 0) {
                aoProgredir?.call(enviados / total);
              }
            },
          );

      return Mensagem.deJson(resposta.data!);
    });
  }

  @override
  Future<String> baixe(Anexo anexo) {
    final Future<String>? emAndamento = _downloads[anexo.id];

    if (emAndamento != null) {
      return emAndamento;
    }

    final Future<String> download = _baixe(anexo);
    _downloads[anexo.id] = download;
    download.catchError((Object erro) {
      _downloads.remove(anexo.id);
      return '';
    });

    return download;
  }

  Future<String> _baixe(Anexo anexo) async {
    final Directory cache = await getApplicationCacheDirectory();
    final Directory pasta = Directory(
      '${cache.path}${Platform.pathSeparator}anexos${Platform.pathSeparator}${anexo.id}',
    );
    final File destino = File(
      '${pasta.path}${Platform.pathSeparator}${_obtenhaNomeSeguro(anexo.nomeArquivo)}',
    );

    if (await destino.exists()) {
      return destino.path;
    }

    await pasta.create(recursive: true);
    final File temporario = File('${destino.path}.parcial');

    try {
      await _servicoHttp.execute<void>((Dio dio) async {
        await dio.download(
          anexo.url,
          temporario.path,
          options: Options(receiveTimeout: _tempoLimiteTransferencia),
        );
      });
      await temporario.rename(destino.path);
    } on ExcecaoAplicacao {
      if (await temporario.exists()) {
        await temporario.delete();
      }

      rethrow;
    }

    return destino.path;
  }

  String _obtenhaNomeSeguro(String nome) {
    final String limpo = nome.replaceAll(RegExp(r'[\\/:*?"<>|\x00-\x1F]'), '_');

    return limpo.isEmpty ? 'arquivo' : limpo;
  }
}
