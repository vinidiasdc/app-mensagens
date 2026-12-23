import 'package:chat_app/dominio/constantes/limites.dart';

final RegExp _formatoEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
final RegExp _formatoNomeUsuario = RegExp(r'^[a-zA-Z0-9._]+$');

String? valideEmail(String? valor) {
  final String email = valor?.trim() ?? '';

  if (email.isEmpty) {
    return 'Informe seu e-mail.';
  }

  return _formatoEmail.hasMatch(email) ? null : 'Informe um e-mail válido.';
}

String? valideSenhaPreenchida(String? valor) {
  return (valor ?? '').isEmpty ? 'Informe sua senha.' : null;
}

String? valideNovaSenha(String? valor) {
  final String senha = valor ?? '';

  if (senha.length < Limites.minimoCaracteresSenha) {
    return 'A senha deve ter no mínimo ${Limites.minimoCaracteresSenha} caracteres.';
  }

  return null;
}

String? valideNomeUsuario(String? valor) {
  final String nome = valor?.trim() ?? '';

  if (nome.length < Limites.minimoCaracteresNomeUsuario) {
    return 'Use ao menos ${Limites.minimoCaracteresNomeUsuario} caracteres.';
  }

  if (!_formatoNomeUsuario.hasMatch(nome)) {
    return 'Use apenas letras, números, ponto e sublinhado.';
  }

  return null;
}
