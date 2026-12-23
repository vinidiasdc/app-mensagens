import 'dart:io';

import 'package:chat_app/apresentacao/cubits/chat_cubit.dart';
import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/telas/tela_imagem.dart';
import 'package:chat_app/apresentacao/utilitarios/formatador_tamanho.dart';
import 'package:chat_app/apresentacao/widgets/icone_arquivo.dart';
import 'package:chat_app/dominio/modelos/anexo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ImagemAnexo extends StatefulWidget {
  const ImagemAnexo({super.key, required this.anexo, required this.titulo});

  static const double largura = 240;
  static const double alturaMaxima = 320;

  final Anexo anexo;
  final String titulo;

  @override
  State<ImagemAnexo> createState() => _ImagemAnexoState();
}

class _ImagemAnexoState extends State<ImagemAnexo> {
  late Future<String?> _arquivo = _obtenha();

  Future<String?> _obtenha() =>
      context.read<ChatCubit>().obtenhaArquivo(widget.anexo);

  void _tenteNovamente() => setState(() => _arquivo = _obtenha());

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final int larguraCache =
        (ImagemAnexo.largura * MediaQuery.devicePixelRatioOf(contexto)).round();

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: FutureBuilder<String?>(
        future: _arquivo,
        builder: (BuildContext contextoFuturo, AsyncSnapshot<String?> retorno) {
          final String? caminho = retorno.data;

          if (retorno.connectionState != ConnectionState.done) {
            return _Espaco(
              cor: cores.superficieSecundaria,
              child: const CircularProgressIndicator(strokeWidth: 2.5),
            );
          }

          if (caminho == null) {
            return InkWell(
              onTap: _tenteNovamente,
              child: _Espaco(
                cor: cores.superficieSecundaria,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(Icons.refresh_rounded, color: cores.textoSuave),
                    const SizedBox(height: 4),
                    Text(
                      'Toque para carregar',
                      style: TextStyle(fontSize: 12, color: cores.textoSuave),
                    ),
                  ],
                ),
              ),
            );
          }

          return GestureDetector(
            onTap: () => TelaImagem.abra(contexto, caminho, widget.titulo),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxHeight: ImagemAnexo.alturaMaxima,
              ),
              child: Image.file(
                File(caminho),
                width: ImagemAnexo.largura,
                fit: BoxFit.cover,
                cacheWidth: larguraCache,
                errorBuilder:
                    (
                      BuildContext contextoErro,
                      Object erro,
                      StackTrace? pilha,
                    ) => _Espaco(
                      cor: cores.superficieSecundaria,
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: cores.textoSuave,
                      ),
                    ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _Espaco extends StatelessWidget {
  const _Espaco({required this.cor, required this.child});

  final Color cor;
  final Widget child;

  @override
  Widget build(BuildContext contexto) {
    return Container(
      width: ImagemAnexo.largura,
      height: 180,
      color: cor,
      alignment: Alignment.center,
      child: child,
    );
  }
}

class CartaoArquivo extends StatefulWidget {
  const CartaoArquivo({super.key, required this.anexo, required this.minha});

  final Anexo anexo;
  final bool minha;

  @override
  State<CartaoArquivo> createState() => _CartaoArquivoState();
}

class _CartaoArquivoState extends State<CartaoArquivo> {
  bool _abrindo = false;

  Future<void> _abra() async {
    if (_abrindo) {
      return;
    }

    setState(() => _abrindo = true);
    await context.read<ChatCubit>().abraAnexo(widget.anexo);

    if (mounted) {
      setState(() => _abrindo = false);
    }
  }

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final Color corTexto = widget.minha
        ? Colors.white
        : contexto.esquema.onSurface;
    final Color corFundo = widget.minha
        ? Colors.white.withValues(alpha: 0.16)
        : cores.superficieSecundaria;
    final String extensao = obtenhaExtensao(widget.anexo.nomeArquivo);
    final String detalhes = <String>[
      if (extensao.isNotEmpty) extensao,
      formateTamanho(widget.anexo.tamanhoBytes),
    ].join(' · ');

    return Material(
      color: corFundo,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _abra,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: widget.minha
                      ? Colors.white.withValues(alpha: 0.22)
                      : cores.primariaSuave,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: _abrindo
                    ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.2,
                          color: widget.minha
                              ? Colors.white
                              : contexto.esquema.primary,
                        ),
                      )
                    : Icon(
                        obtenhaIconeArquivo(widget.anexo.nomeArquivo),
                        color: widget.minha
                            ? Colors.white
                            : contexto.esquema.primary,
                      ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      widget.anexo.nomeArquivo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: corTexto,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      detalhes,
                      style: TextStyle(
                        fontSize: 12,
                        color: corTexto.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
