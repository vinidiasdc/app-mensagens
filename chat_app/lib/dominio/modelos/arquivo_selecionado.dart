import 'dart:typed_data';

class ArquivoSelecionado {
  const ArquivoSelecionado({
    required this.nome,
    required this.tamanhoBytes,
    required this.tipoArquivo,
    required this.ehImagem,
    required this.abraLeitura,
    required this.leiaBytes,
  });

  final String nome;
  final int tamanhoBytes;
  final String tipoArquivo;
  final bool ehImagem;
  final Stream<List<int>> Function() abraLeitura;
  final Future<Uint8List> Function() leiaBytes;
}
