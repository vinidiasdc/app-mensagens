import 'package:chat_app/apresentacao/cubits/conversas_estado.dart';
import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:flutter/material.dart';

class FiltrosConversa extends StatelessWidget {
  const FiltrosConversa({
    super.key,
    required this.selecionado,
    required this.aoSelecionar,
  });

  final FiltroConversas selecionado;
  final ValueChanged<FiltroConversas> aoSelecionar;

  static const Map<FiltroConversas, String> _rotulos =
      <FiltroConversas, String>{
        FiltroConversas.todas: 'Todas',
        FiltroConversas.naoLidas: 'Não lidas',
        FiltroConversas.grupos: 'Grupos',
      };

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final ColorScheme esquema = contexto.esquema;

    return Align(
      alignment: Alignment.centerLeft,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: _rotulos.entries.map((
            MapEntry<FiltroConversas, String> entrada,
          ) {
            final bool ativo = entrada.key == selecionado;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Material(
                color: ativo ? esquema.onSurface : cores.superficieSecundaria,
                borderRadius: BorderRadius.circular(999),
                child: InkWell(
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => aoSelecionar(entrada.key),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 7,
                    ),
                    child: Text(
                      entrada.value,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: ativo ? esquema.surface : cores.textoSuave,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
