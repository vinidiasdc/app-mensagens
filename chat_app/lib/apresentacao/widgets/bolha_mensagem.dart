import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/utilitarios/formatador_data.dart';
import 'package:chat_app/apresentacao/widgets/conteudo_anexo.dart';
import 'package:chat_app/dominio/modelos/anexo.dart';
import 'package:chat_app/dominio/modelos/mensagem.dart';
import 'package:flutter/material.dart';

class BolhaMensagem extends StatelessWidget {
  const BolhaMensagem({
    super.key,
    required this.mensagem,
    required this.minha,
    this.agrupadaComAnterior = false,
    this.corAutor,
  });

  final Mensagem mensagem;
  final bool minha;
  final bool agrupadaComAnterior;
  final Color? corAutor;

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final Color corTexto = minha ? Colors.white : contexto.esquema.onSurface;
    final Color? corAutor = this.corAutor;
    const Radius grande = Radius.circular(18);
    const Radius pequeno = Radius.circular(6);
    final Radius cantoSuperior = agrupadaComAnterior ? pequeno : grande;
    final Anexo? anexo = mensagem.anexo;
    final bool ehImagem = mensagem.ehImagem;
    final EdgeInsets recuoInterno = ehImagem
        ? const EdgeInsets.symmetric(horizontal: 8)
        : EdgeInsets.zero;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(contexto).width * 0.75,
      ),
      child: Container(
        padding: ehImagem
            ? const EdgeInsets.fromLTRB(4, 4, 4, 6)
            : const EdgeInsets.fromLTRB(12, 8, 12, 6),
        decoration: BoxDecoration(
          color: minha ? cores.preenchimento : cores.bolhaRecebida,
          borderRadius: BorderRadius.only(
            topLeft: minha ? grande : cantoSuperior,
            topRight: minha ? cantoSuperior : grande,
            bottomLeft: minha ? grande : pequeno,
            bottomRight: minha ? pequeno : grande,
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: cores.sombra,
              blurRadius: 2,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (corAutor != null)
              Padding(
                padding: recuoInterno.copyWith(
                  bottom: 2,
                  top: ehImagem ? 4 : 0,
                ),
                child: Text(
                  mensagem.nomeRemetente,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: corAutor,
                  ),
                ),
              ),
            if (anexo != null && ehImagem)
              ImagemAnexo(anexo: anexo, titulo: mensagem.nomeRemetente),
            if (anexo != null && !ehImagem)
              CartaoArquivo(anexo: anexo, minha: minha),
            if (mensagem.conteudo.isNotEmpty)
              Padding(
                padding: recuoInterno.copyWith(top: anexo != null ? 6 : 0),
                child: Text(
                  mensagem.conteudo,
                  style: TextStyle(
                    fontSize: 14.5,
                    height: 1.35,
                    color: corTexto,
                  ),
                ),
              ),
            const SizedBox(height: 2),
            Padding(
              padding: recuoInterno,
              child: Align(
                alignment: Alignment.centerRight,
                widthFactor: 1,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      formateHora(mensagem.criadaEm),
                      style: TextStyle(
                        fontSize: 10.5,
                        color: corTexto.withValues(alpha: 0.72),
                      ),
                    ),
                    if (minha) ...<Widget>[
                      const SizedBox(width: 3),
                      Icon(
                        Icons.done_all_rounded,
                        size: 14,
                        color: corTexto.withValues(alpha: 0.85),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
