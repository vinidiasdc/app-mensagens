import 'package:chat_app/dominio/modelos/anexo.dart';
import 'package:chat_app/dominio/modelos/arquivo_selecionado.dart';
import 'package:chat_app/dominio/modelos/mensagem.dart';

abstract interface class RepositorioAnexos {
  Future<Mensagem> envie(
    String conversaId,
    ArquivoSelecionado arquivo, {
    String? legenda,
    void Function(double progresso)? aoProgredir,
  });

  Future<String> baixe(Anexo anexo);
}
