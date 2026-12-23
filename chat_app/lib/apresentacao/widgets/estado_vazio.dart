import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:flutter/material.dart';

class EstadoVazio extends StatelessWidget {
  const EstadoVazio({
    super.key,
    required this.titulo,
    this.texto,
    this.icone,
    this.topo,
  });

  final String titulo;
  final String? texto;
  final IconData? icone;
  final Widget? topo;

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final String? texto = this.texto;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          topo ??
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: cores.primariaSuave,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icone ?? Icons.forum_outlined,
                  color: contexto.esquema.primary,
                  size: 30,
                ),
              ),
          const SizedBox(height: 16),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          if (texto != null) ...<Widget>[
            const SizedBox(height: 6),
            Text(
              texto,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: cores.textoSuave,
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
