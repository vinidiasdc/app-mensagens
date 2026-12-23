import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/utilitarios/formatador_tamanho.dart';
import 'package:chat_app/apresentacao/widgets/icone_arquivo.dart';
import 'package:chat_app/dominio/constantes/limites.dart';
import 'package:chat_app/dominio/modelos/arquivo_selecionado.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TelaPreviaAnexo extends StatefulWidget {
  const TelaPreviaAnexo({
    super.key,
    required this.arquivo,
    required this.destino,
  });

  final ArquivoSelecionado arquivo;
  final String destino;

  static Future<String?> abra(
    BuildContext contexto,
    ArquivoSelecionado arquivo,
    String destino,
  ) {
    return Navigator.of(contexto).push<String>(
      MaterialPageRoute<String>(
        builder: (BuildContext contextoRota) =>
            TelaPreviaAnexo(arquivo: arquivo, destino: destino),
      ),
    );
  }

  @override
  State<TelaPreviaAnexo> createState() => _TelaPreviaAnexoState();
}

class _TelaPreviaAnexoState extends State<TelaPreviaAnexo> {
  final TextEditingController _legenda = TextEditingController();
  late final Future<Uint8List>? _bytes = widget.arquivo.ehImagem
      ? widget.arquivo.leiaBytes()
      : null;

  void _envie() => Navigator.of(context).pop(_legenda.text);

  @override
  void dispose() {
    _legenda.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final bool ehImagem = widget.arquivo.ehImagem;

    return Scaffold(
      backgroundColor: ehImagem ? Colors.black : null,
      appBar: AppBar(
        backgroundColor: ehImagem ? Colors.black : cores.superficie,
        foregroundColor: ehImagem ? Colors.white : null,
        title: Text(
          'Enviar para ${widget.destino}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: ehImagem ? Colors.white : null,
          ),
        ),
      ),
      body: Column(
        children: <Widget>[
          Expanded(
            child: ehImagem
                ? _PreviaImagem(bytes: _bytes!)
                : _PreviaArquivo(arquivo: widget.arquivo),
          ),
          Container(
            color: ehImagem ? Colors.black : cores.superficie,
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: SafeArea(
              top: false,
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: TextField(
                      controller: _legenda,
                      minLines: 1,
                      maxLines: 4,
                      textCapitalization: TextCapitalization.sentences,
                      inputFormatters: <TextInputFormatter>[
                        LengthLimitingTextInputFormatter(
                          Limites.maximoCaracteresMensagem,
                        ),
                      ],
                      decoration: InputDecoration(
                        hintText: 'Adicionar legenda…',
                        filled: true,
                        fillColor: ehImagem
                            ? Colors.white.withValues(alpha: 0.12)
                            : cores.superficieSecundaria,
                        hintStyle: TextStyle(
                          color: ehImagem ? Colors.white70 : cores.textoFraco,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(23),
                          borderSide: BorderSide.none,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(23),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(23),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      style: TextStyle(color: ehImagem ? Colors.white : null),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Material(
                    color: cores.preenchimento,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: _envie,
                      child: const SizedBox(
                        width: 48,
                        height: 48,
                        child: Icon(
                          Icons.send_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviaImagem extends StatelessWidget {
  const _PreviaImagem({required this.bytes});

  final Future<Uint8List> bytes;

  @override
  Widget build(BuildContext contexto) {
    return FutureBuilder<Uint8List>(
      future: bytes,
      builder: (BuildContext contextoFuturo, AsyncSnapshot<Uint8List> retorno) {
        final Uint8List? dados = retorno.data;

        if (dados == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return InteractiveViewer(
          maxScale: 5,
          child: Center(child: Image.memory(dados, fit: BoxFit.contain)),
        );
      },
    );
  }
}

class _PreviaArquivo extends StatelessWidget {
  const _PreviaArquivo({required this.arquivo});

  final ArquivoSelecionado arquivo;

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: cores.primariaSuave,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Icon(
                obtenhaIconeArquivo(arquivo.nome),
                size: 48,
                color: contexto.esquema.primary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              arquivo.nome,
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              formateTamanho(arquivo.tamanhoBytes),
              style: TextStyle(fontSize: 14, color: cores.textoSuave),
            ),
          ],
        ),
      ),
    );
  }
}
