String obtenhaIniciais(String nome) {
  final List<String> partes = nome
      .trim()
      .split(RegExp(r'[\s._-]+'))
      .where((String parte) => parte.isNotEmpty)
      .toList();

  if (partes.isEmpty) {
    return '?';
  }

  if (partes.length == 1) {
    return partes.first
        .substring(0, partes.first.length >= 2 ? 2 : 1)
        .toUpperCase();
  }

  return (partes.first[0] + partes.last[0]).toUpperCase();
}

String obtenhaPrimeiroNome(String nome) =>
    nome.trim().split(RegExp(r'\s+')).first;
