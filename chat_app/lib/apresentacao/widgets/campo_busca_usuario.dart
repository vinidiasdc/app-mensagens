import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:flutter/material.dart';

class CampoBusca extends StatefulWidget {
  const CampoBusca({
    super.key,
    required this.dica,
    required this.aoMudar,
    this.autofoco = false,
  });

  final String dica;
  final ValueChanged<String> aoMudar;
  final bool autofoco;

  @override
  State<CampoBusca> createState() => _CampoBuscaState();
}

class _CampoBuscaState extends State<CampoBusca> {
  final TextEditingController _controlador = TextEditingController();

  void _limpe() {
    _controlador.clear();
    widget.aoMudar('');
    setState(() {});
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final OutlineInputBorder semBorda = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: TextField(
        controller: _controlador,
        autofocus: widget.autofoco,
        textInputAction: TextInputAction.search,
        onChanged: (String valor) {
          widget.aoMudar(valor);
          setState(() {});
        },
        decoration: InputDecoration(
          hintText: widget.dica,
          isDense: true,
          fillColor: cores.superficieSecundaria,
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
          prefixIcon: const Icon(Icons.search_rounded, size: 20),
          suffixIcon: _controlador.text.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Limpar busca',
                  icon: const Icon(Icons.close_rounded, size: 18),
                  onPressed: _limpe,
                ),
          border: semBorda,
          enabledBorder: semBorda,
          focusedBorder: semBorda,
        ),
      ),
    );
  }
}
