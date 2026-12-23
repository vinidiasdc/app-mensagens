class ExcecaoAplicacao implements Exception {
  const ExcecaoAplicacao(this.mensagem);

  final String mensagem;

  @override
  String toString() => mensagem;
}
