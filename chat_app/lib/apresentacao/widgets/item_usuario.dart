import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/widgets/avatar_usuario.dart';
import 'package:flutter/material.dart';

class ItemUsuario extends StatelessWidget {
  const ItemUsuario({
    super.key,
    required this.id,
    required this.nomeExibicao,
    required this.nomeUsuario,
    this.titulo,
    this.aoTocar,
    this.acessorio,
    this.tamanhoAvatar = 44,
  });

  final String id;
  final String nomeExibicao;
  final String nomeUsuario;
  final String? titulo;
  final VoidCallback? aoTocar;
  final Widget? acessorio;
  final double tamanhoAvatar;

  @override
  Widget build(BuildContext contexto) {
    final Widget? acessorio = this.acessorio;

    return InkWell(
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: <Widget>[
            AvatarUsuario(
              nome: nomeExibicao,
              semente: id,
              tamanho: tamanhoAvatar,
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    titulo ?? nomeExibicao,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '@$nomeUsuario',
                    style: TextStyle(
                      fontSize: 13,
                      color: contexto.cores.textoSuave,
                    ),
                  ),
                ],
              ),
            ),
            ?acessorio,
          ],
        ),
      ),
    );
  }
}

class ItemAcao extends StatelessWidget {
  const ItemAcao({
    super.key,
    required this.icone,
    required this.titulo,
    required this.aoTocar,
  });

  final IconData icone;
  final String titulo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext contexto) {
    final Color primaria = contexto.esquema.primary;

    return InkWell(
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
        child: Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: contexto.cores.primariaSuave,
                shape: BoxShape.circle,
              ),
              child: Icon(icone, color: primaria, size: 22),
            ),
            const SizedBox(width: 13),
            Text(
              titulo,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: primaria,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
