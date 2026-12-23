import 'package:chat_app/dominio/enumeradores/tipo_mensagem.dart';
import 'package:chat_app/dominio/modelos/mensagem.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Mensagem lê imagem com anexo e legenda', () {
    final Mensagem mensagem = Mensagem.deJson(<String, dynamic>{
      'id': 'm1',
      'conversaId': 'c1',
      'remetenteId': 'u1',
      'nomeRemetente': 'teste.alice',
      'tipo': 1,
      'conteudo': 'minha foto',
      'anexo': <String, dynamic>{
        'id': 'a1',
        'nomeArquivo': 'foto.jpg',
        'tipoArquivo': 'image/jpeg',
        'tamanhoBytes': 2048,
        'url': '/conversas/c1/anexos/a1',
      },
      'criadaEm': '2026-12-13T10:00:00Z',
    });

    expect(mensagem.tipo, TipoMensagem.imagem);
    expect(mensagem.ehImagem, isTrue);
    expect(mensagem.anexo!.url, '/conversas/c1/anexos/a1');
    expect(mensagem.anexo!.tamanhoBytes, 2048);
  });

  test('Mensagem de arquivo sem legenda e mensagem antiga sem tipo', () {
    final Mensagem arquivo = Mensagem.deJson(<String, dynamic>{
      'id': 'm2',
      'conversaId': 'c1',
      'remetenteId': 'u1',
      'nomeRemetente': 'teste.alice',
      'tipo': 4,
      'conteudo': null,
      'anexo': <String, dynamic>{
        'id': 'a2',
        'nomeArquivo': 'relatorio.pdf',
        'tipoArquivo': 'application/pdf',
        'tamanhoBytes': 10,
        'url': '/conversas/c1/anexos/a2',
      },
      'criadaEm': '2026-12-13T10:00:00Z',
    });
    final Mensagem texto = Mensagem.deJson(<String, dynamic>{
      'id': 'm3',
      'conversaId': 'c1',
      'remetenteId': 'u1',
      'nomeRemetente': 'teste.alice',
      'conteudo': 'oi',
      'criadaEm': '2026-12-13T10:00:00Z',
    });

    expect(arquivo.tipo, TipoMensagem.arquivo);
    expect(arquivo.ehImagem, isFalse);
    expect(arquivo.conteudo, '');
    expect(texto.tipo, TipoMensagem.texto);
    expect(texto.anexo, isNull);
  });
}
