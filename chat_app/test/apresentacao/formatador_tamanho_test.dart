import 'package:chat_app/apresentacao/utilitarios/formatador_tamanho.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('formata tamanhos em B, KB e MB', () {
    expect(formateTamanho(512), '512 B');
    expect(formateTamanho(2048), '2 KB');
    expect(formateTamanho(1572864), '1,5 MB');
  });

  test('obtém a extensão do nome do arquivo', () {
    expect(obtenhaExtensao('relatório final.pdf'), 'PDF');
    expect(obtenhaExtensao('sem_extensao'), '');
    expect(obtenhaExtensao('.oculto'), '');
  });
}
