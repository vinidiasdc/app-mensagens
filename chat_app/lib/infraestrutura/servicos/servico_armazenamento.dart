import 'dart:convert';

import 'package:chat_app/dominio/modelos/sessao.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ServicoArmazenamento {
  ServicoArmazenamento({FlutterSecureStorage? armazenamento})
    : _armazenamento = armazenamento ?? const FlutterSecureStorage();

  static const String _chaveSessao = 'sessao';

  final FlutterSecureStorage _armazenamento;

  Future<void> salveSessao(Sessao sessao) {
    return _armazenamento.write(
      key: _chaveSessao,
      value: jsonEncode(sessao.paraJson()),
    );
  }

  Future<Sessao?> obtenhaSessao() async {
    final String? conteudo = await _armazenamento.read(key: _chaveSessao);

    if (conteudo == null) {
      return null;
    }

    try {
      return Sessao.deJson(jsonDecode(conteudo) as Map<String, dynamic>);
    } on Object {
      return null;
    }
  }

  Future<void> removaSessao() => _armazenamento.delete(key: _chaveSessao);
}
