class Anexo {
  const Anexo({
    required this.id,
    required this.nomeArquivo,
    required this.tipoArquivo,
    required this.tamanhoBytes,
    required this.url,
  });

  final String id;
  final String nomeArquivo;
  final String tipoArquivo;
  final int tamanhoBytes;
  final String url;

  factory Anexo.deJson(Map<String, dynamic> json) {
    return Anexo(
      id: json['id'] as String,
      nomeArquivo: json['nomeArquivo'] as String,
      tipoArquivo: json['tipoArquivo'] as String,
      tamanhoBytes: (json['tamanhoBytes'] as num).toInt(),
      url: json['url'] as String,
    );
  }
}
