import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:flutter/material.dart';

class CampoTexto extends StatefulWidget {
  const CampoTexto({
    super.key,
    required this.controlador,
    this.rotulo,
    this.dica,
    this.icone,
    this.senha = false,
    this.validador,
    this.tipoTeclado,
    this.acaoTeclado,
    this.aoSubmeter,
    this.aoMudar,
    this.dicasPreenchimento,
    this.habilitado = true,
  });

  final TextEditingController controlador;
  final String? rotulo;
  final String? dica;
  final IconData? icone;
  final bool senha;
  final FormFieldValidator<String>? validador;
  final TextInputType? tipoTeclado;
  final TextInputAction? acaoTeclado;
  final ValueChanged<String>? aoSubmeter;
  final ValueChanged<String>? aoMudar;
  final Iterable<String>? dicasPreenchimento;
  final bool habilitado;

  @override
  State<CampoTexto> createState() => _CampoTextoState();
}

class _CampoTextoState extends State<CampoTexto> {
  bool _oculto = true;

  @override
  Widget build(BuildContext contexto) {
    final String? rotulo = widget.rotulo;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (rotulo != null) ...<Widget>[
          Text(
            rotulo,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: contexto.cores.textoSuave,
            ),
          ),
          const SizedBox(height: 6),
        ],
        TextFormField(
          controller: widget.controlador,
          enabled: widget.habilitado,
          obscureText: widget.senha && _oculto,
          validator: widget.validador,
          keyboardType: widget.tipoTeclado,
          textInputAction: widget.acaoTeclado,
          onFieldSubmitted: widget.aoSubmeter,
          onChanged: widget.aoMudar,
          autofillHints: widget.dicasPreenchimento,
          style: const TextStyle(fontSize: 15),
          decoration: InputDecoration(
            hintText: widget.dica,
            prefixIcon: widget.icone == null
                ? null
                : Icon(widget.icone, size: 20),
            suffixIcon: widget.senha
                ? IconButton(
                    tooltip: _oculto ? 'Mostrar senha' : 'Ocultar senha',
                    icon: Icon(
                      _oculto
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _oculto = !_oculto),
                  )
                : null,
          ),
        ),
      ],
    );
  }
}
