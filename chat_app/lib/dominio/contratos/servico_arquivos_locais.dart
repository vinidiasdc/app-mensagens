import 'package:chat_app/dominio/enumeradores/origem_anexo.dart';
import 'package:chat_app/dominio/modelos/arquivo_selecionado.dart';

abstract interface class ServicoArquivosLocais {
  Future<ArquivoSelecionado?> selecione(OrigemAnexo origem);

  Future<void> abra(String caminho, String tipoArquivo);
}
