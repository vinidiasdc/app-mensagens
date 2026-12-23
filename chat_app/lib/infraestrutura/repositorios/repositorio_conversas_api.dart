import 'package:chat_app/dominio/contratos/repositorio_conversas.dart';
import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:chat_app/dominio/modelos/membro.dart';
import 'package:chat_app/dominio/modelos/mensagem.dart';
import 'package:chat_app/dominio/modelos/usuario.dart';
import 'package:chat_app/infraestrutura/servicos/servico_http.dart';
import 'package:dio/dio.dart';

class RepositorioConversasApi implements RepositorioConversas {
  RepositorioConversasApi({required this._servicoHttp});

  final ServicoHttp _servicoHttp;

  @override
  Future<List<Usuario>> busqueUsuarios(String termo) {
    return _servicoHttp.execute<List<Usuario>>((Dio dio) async {
      final Response<List<dynamic>> resposta = await dio.get<List<dynamic>>(
        '/usuarios',
        queryParameters: <String, dynamic>{'busca': termo, 'limite': 20},
      );

      return resposta.data!
          .map((dynamic item) => Usuario.deJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<List<Conversa>> liste() {
    return _servicoHttp.execute<List<Conversa>>((Dio dio) async {
      final Response<List<dynamic>> resposta = await dio.get<List<dynamic>>(
        '/conversas',
      );

      return resposta.data!
          .map((dynamic item) => Conversa.deJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<Conversa> abraPrivada(String destinatarioId) {
    return _servicoHttp.execute<Conversa>((Dio dio) async {
      final Response<Map<String, dynamic>> resposta = await dio
          .post<Map<String, dynamic>>(
            '/conversas/privadas',
            data: <String, String>{'destinatarioId': destinatarioId},
          );

      return Conversa.deJson(resposta.data!);
    });
  }

  @override
  Future<Conversa> crieGrupo(String nome, List<String> participantes) {
    return _servicoHttp.execute<Conversa>((Dio dio) async {
      final Response<Map<String, dynamic>> resposta = await dio
          .post<Map<String, dynamic>>(
            '/conversas/grupos',
            data: <String, dynamic>{
              'nome': nome,
              'participantes': participantes,
            },
          );

      return Conversa.deJson(resposta.data!);
    });
  }

  @override
  Future<List<Mensagem>> listeMensagens(
    String conversaId, {
    DateTime? antes,
    int limite = 50,
  }) {
    return _servicoHttp.execute<List<Mensagem>>((Dio dio) async {
      final Response<List<dynamic>> resposta = await dio.get<List<dynamic>>(
        '/conversas/$conversaId/mensagens',
        queryParameters: <String, dynamic>{
          'limite': limite,
          if (antes != null) 'antes': antes.toUtc().toIso8601String(),
        },
      );

      return resposta.data!
          .map((dynamic item) => Mensagem.deJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<List<Membro>> listeMembros(String conversaId) {
    return _servicoHttp.execute<List<Membro>>((Dio dio) async {
      final Response<List<dynamic>> resposta = await dio.get<List<dynamic>>(
        '/conversas/$conversaId/membros',
      );

      return resposta.data!
          .map((dynamic item) => Membro.deJson(item as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<void> adicioneMembro(String conversaId, String usuarioId) {
    return _servicoHttp.execute<void>((Dio dio) async {
      await dio.post<void>(
        '/conversas/$conversaId/membros',
        data: <String, String>{'usuarioId': usuarioId},
      );
    });
  }

  @override
  Future<void> removaMembro(String conversaId, String usuarioId) {
    return _servicoHttp.execute<void>((Dio dio) async {
      await dio.delete<void>('/conversas/$conversaId/membros/$usuarioId');
    });
  }
}
