enum TipoMensagem {
  texto,
  imagem,
  video,
  audio,
  arquivo;

  static TipoMensagem deNumero(int numero) =>
      numero >= 0 && numero < TipoMensagem.values.length
      ? TipoMensagem.values[numero]
      : TipoMensagem.arquivo;
}
