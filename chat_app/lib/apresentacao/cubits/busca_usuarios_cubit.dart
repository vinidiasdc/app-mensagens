import 'dart:async';

import 'package:chat_app/apresentacao/cubits/busca_usuarios_estado.dart';
import 'package:chat_app/dominio/constantes/limites.dart';
import 'package:chat_app/dominio/contratos/repositorio_conversas.dart';
import 'package:chat_app/dominio/excecoes/excecao_aplicacao.dart';
import 'package:chat_app/dominio/modelos/usuario.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class BuscaUsuariosCubit extends Cubit<BuscaUsuariosEstado> {
  BuscaUsuariosCubit({
    required this._repositorio,
    this.idsIgnorados = const <String>{},
  }) : super(const BuscaUsuariosEstado());

  static const Duration _espera = Duration(milliseconds: 400);

  final RepositorioConversas _repositorio;
  final Set<String> idsIgnorados;
  Timer? _temporizador;
  String _termoAtual = '';

  void altereTermo(String termo) {
    _temporizador?.cancel();
    _termoAtual = termo.trim();

    if (_termoAtual.length < Limites.minimoCaracteresBusca) {
      emit(const BuscaUsuariosEstado());
      return;
    }

    final String termoDaBusca = _termoAtual;
    emit(const BuscaUsuariosEstado(carregando: true));
    _temporizador = Timer(_espera, () => _busque(termoDaBusca));
  }

  Future<void> _busque(String termo) async {
    try {
      final List<Usuario> usuarios = await _repositorio.busqueUsuarios(termo);

      if (isClosed || termo != _termoAtual) {
        return;
      }

      emit(
        BuscaUsuariosEstado(
          usuarios: usuarios
              .where((Usuario usuario) => !idsIgnorados.contains(usuario.id))
              .toList(),
          buscou: true,
        ),
      );
    } on ExcecaoAplicacao catch (erro) {
      if (!isClosed && termo == _termoAtual) {
        emit(BuscaUsuariosEstado(buscou: true, erro: erro.mensagem));
      }
    }
  }

  @override
  Future<void> close() {
    _temporizador?.cancel();

    return super.close();
  }
}
