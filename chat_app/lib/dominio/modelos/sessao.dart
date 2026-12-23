import 'package:chat_app/dominio/modelos/usuario.dart';

class Sessao {
  const Sessao({
    required this.token,
    required this.expiracao,
    required this.usuario,
  });

  final String token;
  final DateTime expiracao;
  final Usuario usuario;

  bool get expirada => DateTime.now().toUtc().isAfter(expiracao.toUtc());

  factory Sessao.deJson(Map<String, dynamic> json) {
    return Sessao(
      token: json['token'] as String,
      expiracao: DateTime.parse(json['expiracao'] as String),
      usuario: Usuario.deJson(json['usuario'] as Map<String, dynamic>),
    );
  }

  Map<String, dynamic> paraJson() {
    return <String, dynamic>{
      'token': token,
      'expiracao': expiracao.toUtc().toIso8601String(),
      'usuario': usuario.paraJson(),
    };
  }
}
