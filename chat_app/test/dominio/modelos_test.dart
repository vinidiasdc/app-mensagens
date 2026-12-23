import 'package:chat_app/dominio/enumeradores/tipo_conversa.dart';
import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:chat_app/dominio/modelos/sessao.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Sessao', () {
    final Map<String, dynamic> json = <String, dynamic>{
      'token': 'abc',
      'expiracao': '2099-01-01T00:00:00.0000000Z',
      'usuario': <String, dynamic>{
        'id': '11111111-1111-1111-1111-111111111111',
        'nomeUsuario': 'ana',
        'nomeExibicao': 'Ana',
      },
    };

    test('lê a resposta do servidor', () {
      final Sessao sessao = Sessao.deJson(json);

      expect(sessao.token, 'abc');
      expect(sessao.usuario.nomeUsuario, 'ana');
      expect(sessao.expirada, isFalse);
    });

    test('fica expirada quando a data já passou', () {
      final Sessao sessao = Sessao.deJson(<String, dynamic>{
        ...json,
        'expiracao': '2000-01-01T00:00:00Z',
      });

      expect(sessao.expirada, isTrue);
    });

    test('mantém os dados ao serializar e ler de novo', () {
      final Sessao original = Sessao.deJson(json);
      final Sessao copia = Sessao.deJson(original.paraJson());

      expect(copia.token, original.token);
      expect(copia.usuario.id, original.usuario.id);
    });
  });

  group('Conversa', () {
    test('lê conversa privada com a última mensagem', () {
      final Conversa conversa = Conversa.deJson(<String, dynamic>{
        'id': 'c1',
        'tipo': 0,
        'nome': 'Bia',
        'interlocutorId': 'u2',
        'criadoPor': 'u1',
        'ultimaMensagem': <String, dynamic>{
          'id': 'm1',
          'conversaId': 'c1',
          'remetenteId': 'u2',
          'nomeRemetente': 'Bia',
          'conteudo': 'Oi',
          'criadaEm': '2026-12-11T20:00:00.1234567Z',
        },
      });

      expect(conversa.tipo, TipoConversa.privada);
      expect(conversa.ehGrupo, isFalse);
      expect(conversa.ultimaMensagem?.conteudo, 'Oi');
    });

    test('lê grupo sem mensagens', () {
      final Conversa conversa = Conversa.deJson(<String, dynamic>{
        'id': 'c2',
        'tipo': 1,
        'nome': 'Time',
        'interlocutorId': null,
        'criadoPor': 'u1',
        'ultimaMensagem': null,
      });

      expect(conversa.ehGrupo, isTrue);
      expect(conversa.ultimaMensagem, isNull);
    });
  });
}
