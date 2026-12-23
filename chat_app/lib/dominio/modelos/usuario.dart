class Usuario {
  const Usuario({
    required this.id,
    required this.nomeUsuario,
    required this.nomeExibicao,
  });

  final String id;
  final String nomeUsuario;
  final String nomeExibicao;

  factory Usuario.deJson(Map<String, dynamic> json) {
    return Usuario(
      id: json['id'] as String,
      nomeUsuario: json['nomeUsuario'] as String,
      nomeExibicao: json['nomeExibicao'] as String,
    );
  }

  Map<String, dynamic> paraJson() {
    return <String, dynamic>{
      'id': id,
      'nomeUsuario': nomeUsuario,
      'nomeExibicao': nomeExibicao,
    };
  }
}
