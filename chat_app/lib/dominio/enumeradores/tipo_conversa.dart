enum TipoConversa {
  privada,
  grupo;

  static TipoConversa deNumero(int numero) => TipoConversa.values[numero];
}
