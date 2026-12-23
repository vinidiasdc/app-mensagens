String formateTamanho(int bytes) {
  if (bytes < 1024) {
    return '$bytes B';
  }

  final double kilobytes = bytes / 1024;

  if (kilobytes < 1024) {
    return '${kilobytes.toStringAsFixed(0)} KB';
  }

  return '${(kilobytes / 1024).toStringAsFixed(1).replaceAll('.', ',')} MB';
}

String obtenhaExtensao(String nome) {
  final int ponto = nome.lastIndexOf('.');

  return ponto <= 0 || ponto == nome.length - 1
      ? ''
      : nome.substring(ponto + 1).toUpperCase();
}
