import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/dominio/constantes/limites.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CompositorMensagem extends StatefulWidget {
  const CompositorMensagem({
    super.key,
    required this.aoEnviar,
    required this.aoAnexar,
  });

  final Future<bool> Function(String texto) aoEnviar;
  final VoidCallback aoAnexar;

  @override
  State<CompositorMensagem> createState() => _CompositorMensagemState();
}

class _CompositorMensagemState extends State<CompositorMensagem> {
  final TextEditingController _controlador = TextEditingController();
  final FocusNode _foco = FocusNode();
  bool _enviando = false;

  bool get _podeEnviar => !_enviando && _controlador.text.trim().isNotEmpty;

  Future<void> _envie() async {
    if (!_podeEnviar) {
      return;
    }

    setState(() => _enviando = true);
    final bool enviou = await widget.aoEnviar(_controlador.text);

    if (!mounted) {
      return;
    }

    if (enviou) {
      _controlador.clear();
    }

    setState(() => _enviando = false);
    _foco.requestFocus();
  }

  @override
  void dispose() {
    _controlador.dispose();
    _foco.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final int tamanho = _controlador.text.length;

    return Container(
      decoration: BoxDecoration(
        color: cores.superficie,
        border: Border(top: BorderSide(color: cores.borda)),
      ),
      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: <Widget>[
            Expanded(
              child: Container(
                constraints: const BoxConstraints(minHeight: 46),
                padding: const EdgeInsets.only(left: 16, right: 4),
                decoration: BoxDecoration(
                  color: cores.superficieSecundaria,
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _controlador,
                        focusNode: _foco,
                        minLines: 1,
                        maxLines: 5,
                        textInputAction: TextInputAction.send,
                        textCapitalization: TextCapitalization.sentences,
                        inputFormatters: <TextInputFormatter>[
                          LengthLimitingTextInputFormatter(
                            Limites.maximoCaracteresMensagem,
                          ),
                        ],
                        onChanged: (String valor) => setState(() {}),
                        onSubmitted: (String valor) => _envie(),
                        decoration: const InputDecoration(
                          hintText: 'Mensagem',
                          filled: false,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 13),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                        ),
                      ),
                    ),
                    if (tamanho > 0)
                      Text(
                        '$tamanho/${Limites.maximoCaracteresMensagem}',
                        style: TextStyle(fontSize: 11, color: cores.textoFraco),
                      ),
                    IconButton(
                      tooltip: 'Anexar',
                      onPressed: widget.aoAnexar,
                      icon: Icon(
                        Icons.attach_file_rounded,
                        color: cores.textoSuave,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: _podeEnviar
                  ? cores.preenchimento
                  : cores.superficieSecundaria,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: _podeEnviar ? _envie : null,
                child: SizedBox(
                  width: 46,
                  height: 46,
                  child: Icon(
                    Icons.send_rounded,
                    size: 21,
                    color: _podeEnviar ? Colors.white : cores.textoFraco,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
