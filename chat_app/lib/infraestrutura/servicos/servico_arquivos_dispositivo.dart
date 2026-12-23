import 'package:chat_app/dominio/contratos/servico_arquivos_locais.dart';
import 'package:chat_app/dominio/enumeradores/origem_anexo.dart';
import 'package:chat_app/dominio/excecoes/excecao_aplicacao.dart';
import 'package:chat_app/dominio/modelos/arquivo_selecionado.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:open_filex/open_filex.dart';

class ServicoArquivosDispositivo implements ServicoArquivosLocais {
  ServicoArquivosDispositivo({ImagePicker? seletorImagem})
    : _seletorImagem = seletorImagem ?? ImagePicker();

  static const double _dimensaoMaximaImagem = 2048;
  static const int _qualidadeImagem = 85;
  static const String _tipoPadrao = 'application/octet-stream';
  static const Map<String, String> _tiposPorExtensao = <String, String>{
    'jpg': 'image/jpeg',
    'jpeg': 'image/jpeg',
    'png': 'image/png',
    'gif': 'image/gif',
    'webp': 'image/webp',
    'heic': 'image/heic',
    'pdf': 'application/pdf',
    'txt': 'text/plain',
    'csv': 'text/csv',
    'zip': 'application/zip',
    'doc': 'application/msword',
    'docx':
        'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
    'xls': 'application/vnd.ms-excel',
    'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
    'ppt': 'application/vnd.ms-powerpoint',
    'pptx':
        'application/vnd.openxmlformats-officedocument.presentationml.presentation',
    'mp3': 'audio/mpeg',
    'mp4': 'video/mp4',
  };
  static const Set<String> _extensoesImagem = <String>{
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp',
  };

  final ImagePicker _seletorImagem;

  @override
  Future<ArquivoSelecionado?> selecione(OrigemAnexo origem) async {
    try {
      return switch (origem) {
        OrigemAnexo.galeria => await _selecioneImagem(ImageSource.gallery),
        OrigemAnexo.camera => await _selecioneImagem(ImageSource.camera),
        OrigemAnexo.arquivo => await _selecioneArquivo(),
      };
    } on ExcecaoAplicacao {
      rethrow;
    } on Exception {
      throw const ExcecaoAplicacao('Não foi possível acessar o arquivo.');
    }
  }

  @override
  Future<void> abra(String caminho, String tipoArquivo) async {
    final OpenResult resultado = await OpenFilex.open(
      caminho,
      type: tipoArquivo == _tipoPadrao ? null : tipoArquivo,
    );

    switch (resultado.type) {
      case ResultType.done:
        return;
      case ResultType.noAppToOpen:
        throw const ExcecaoAplicacao(
          'Nenhum aplicativo instalado consegue abrir este arquivo.',
        );
      case ResultType.fileNotFound:
      case ResultType.permissionDenied:
      case ResultType.error:
        throw const ExcecaoAplicacao('Não foi possível abrir o arquivo.');
    }
  }

  Future<ArquivoSelecionado?> _selecioneImagem(ImageSource origem) async {
    final XFile? imagem = await _seletorImagem.pickImage(
      source: origem,
      maxWidth: _dimensaoMaximaImagem,
      maxHeight: _dimensaoMaximaImagem,
      imageQuality: _qualidadeImagem,
    );

    if (imagem == null) {
      return null;
    }

    return _convertaArquivo(imagem, _crieNomeFoto(imagem.name), ehImagem: true);
  }

  String _crieNomeFoto(String nomeOriginal) {
    final DateTime agora = DateTime.now();
    final String data = <int>[
      agora.year,
      agora.month,
      agora.day,
      agora.hour,
      agora.minute,
      agora.second,
    ].map((int parte) => parte.toString().padLeft(2, '0')).join();
    final int ponto = nomeOriginal.lastIndexOf('.');
    final String extensao = ponto >= 0
        ? nomeOriginal.substring(ponto).toLowerCase()
        : '.jpg';

    return 'foto_$data$extensao';
  }

  Future<ArquivoSelecionado?> _selecioneArquivo() async {
    final PlatformFile? arquivo = await FilePicker.pickFile();

    if (arquivo == null) {
      return null;
    }

    final String extensao = (arquivo.extension ?? '').toLowerCase();

    return _convertaArquivo(
      arquivo.xFile,
      arquivo.name,
      ehImagem: _extensoesImagem.contains(extensao),
    );
  }

  Future<ArquivoSelecionado> _convertaArquivo(
    XFile arquivo,
    String nome, {
    required bool ehImagem,
  }) async {
    final int tamanho = await arquivo.length();
    final String extensao = nome.contains('.')
        ? nome.substring(nome.lastIndexOf('.') + 1).toLowerCase()
        : '';

    return ArquivoSelecionado(
      nome: nome,
      tamanhoBytes: tamanho,
      tipoArquivo:
          _tiposPorExtensao[extensao] ?? arquivo.mimeType ?? _tipoPadrao,
      ehImagem: ehImagem,
      abraLeitura: arquivo.openRead,
      leiaBytes: arquivo.readAsBytes,
    );
  }
}
