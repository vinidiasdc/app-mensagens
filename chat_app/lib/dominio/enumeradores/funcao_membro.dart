enum FuncaoMembro {
  membro,
  administrador;

  static FuncaoMembro deNumero(int numero) => FuncaoMembro.values[numero];
}
