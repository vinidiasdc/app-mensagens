import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/utilitarios/formatador_data.dart';
import 'package:chat_app/apresentacao/utilitarios/texto.dart';
import 'package:chat_app/apresentacao/widgets/avatar_usuario.dart';
import 'package:chat_app/dominio/enumeradores/tipo_mensagem.dart';
import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:chat_app/dominio/modelos/mensagem.dart';
import 'package:flutter/material.dart';

class ItemConversa extends StatelessWidget {
  const ItemConversa({
    super.key,
    required this.conversa,
    required this.usuarioId,
    required this.aoTocar,
  });

  final Conversa conversa;
  final String usuarioId;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final Color primaria = contexto.esquema.primary;
    final Mensagem? ultima = conversa.ultimaMensagem;
    final bool temNaoLidas = conversa.naoLidas > 0;
    final bool minha = ultima?.remetenteId == usuarioId;

    return InkWell(
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: <Widget>[
            AvatarUsuario(
              nome: conversa.nome,
              semente: conversa.interlocutorId ?? conversa.id,
              ehGrupo: conversa.ehGrupo,
              tamanho: 50,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      if (conversa.ehGrupo) ...<Widget>[
                        Icon(
                          Icons.people_alt_outlined,
                          size: 15,
                          color: cores.textoFraco,
                        ),
                        const SizedBox(width: 4),
                      ],
                      Expanded(
                        child: Text(
                          conversa.nome,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (ultima != null)
                        Text(
                          formateDataConversa(ultima.criadaEm),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: temNaoLidas
                                ? FontWeight.w700
                                : FontWeight.w400,
                            color: temNaoLidas ? primaria : cores.textoFraco,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: <Widget>[
                      if (minha) ...<Widget>[
                        Icon(Icons.done_all_rounded, size: 16, color: primaria),
                        const SizedBox(width: 4),
                      ],
                      Expanded(child: _construaPrevia(contexto, ultima, minha)),
                      if (temNaoLidas) _Contador(conversa.naoLidas),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construaPrevia(BuildContext contexto, Mensagem? ultima, bool minha) {
    final CoresChat cores = contexto.cores;
    if (ultima == null) {
      return Text(
        'Nenhuma mensagem ainda',
        style: TextStyle(
          fontSize: 14,
          fontStyle: FontStyle.italic,
          color: cores.textoFraco,
        ),
      );
    }

    return Text.rich(
      TextSpan(
        children: <InlineSpan>[
          if (conversa.ehGrupo && !minha)
            TextSpan(
              text: '${obtenhaPrimeiroNome(ultima.nomeRemetente)}: ',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: contexto.esquema.onSurface,
              ),
            ),
          ..._construaConteudoPrevia(ultima, cores.textoFraco),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(fontSize: 14, color: cores.textoSuave),
    );
  }
}

List<InlineSpan> _construaConteudoPrevia(Mensagem mensagem, Color corIcone) {
  final IconData? icone = switch (mensagem.tipo) {
    TipoMensagem.texto => null,
    TipoMensagem.imagem => Icons.photo_camera_rounded,
    _ => Icons.attach_file_rounded,
  };
  final String texto = switch (mensagem.tipo) {
    TipoMensagem.texto => mensagem.conteudo,
    TipoMensagem.imagem =>
      mensagem.conteudo.isNotEmpty ? mensagem.conteudo : 'Foto',
    _ =>
      mensagem.conteudo.isNotEmpty
          ? mensagem.conteudo
          : mensagem.anexo?.nomeArquivo ?? 'Arquivo',
  };

  return <InlineSpan>[
    if (icone != null)
      WidgetSpan(
        alignment: PlaceholderAlignment.middle,
        child: Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Icon(icone, size: 15, color: corIcone),
        ),
      ),
    TextSpan(text: texto),
  ];
}

class _Contador extends StatelessWidget {
  const _Contador(this.quantidade);

  final int quantidade;

  @override
  Widget build(BuildContext contexto) {
    return Container(
      constraints: const BoxConstraints(minWidth: 20),
      height: 20,
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 6),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: contexto.cores.preenchimento,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        quantidade > 99 ? '99+' : '$quantidade',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
