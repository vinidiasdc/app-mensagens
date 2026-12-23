import 'package:chat_app/apresentacao/cubits/chat_estado.dart';
import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/widgets/icone_arquivo.dart';
import 'package:flutter/material.dart';

class EnvioEmAndamento extends StatelessWidget {
  const EnvioEmAndamento({super.key, required this.envio});

  final EnvioAnexo envio;

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final int porcentagem = (envio.progresso * 100).clamp(0, 100).round();

    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          width: 240,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          decoration: BoxDecoration(
            color: cores.preenchimento.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Icon(
                    envio.ehImagem
                        ? Icons.image_rounded
                        : obtenhaIconeArquivo(envio.nome),
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      envio.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '$porcentagem%',
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: envio.progresso > 0 ? envio.progresso : null,
                  minHeight: 4,
                  color: Colors.white,
                  backgroundColor: Colors.white.withValues(alpha: 0.3),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
