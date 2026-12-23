import 'package:chat_app/apresentacao/cubits/busca_usuarios_estado.dart';
import 'package:chat_app/apresentacao/widgets/estado_vazio.dart';
import 'package:chat_app/apresentacao/widgets/secao_titulo.dart';
import 'package:chat_app/dominio/constantes/limites.dart';
import 'package:chat_app/dominio/modelos/usuario.dart';
import 'package:flutter/material.dart';

class ListaUsuarios extends StatelessWidget {
  const ListaUsuarios({
    super.key,
    required this.estado,
    required this.construaItem,
    this.cabecalho = const <Widget>[],
  });

  final BuscaUsuariosEstado estado;
  final Widget Function(Usuario usuario) construaItem;
  final List<Widget> cabecalho;

  @override
  Widget build(BuildContext contexto) {
    final String? erro = estado.erro;

    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: <Widget>[
        ...cabecalho,
        if (estado.carregando)
          const Padding(
            padding: EdgeInsets.all(32),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (erro != null)
          EstadoVazio(
            icone: Icons.wifi_off_rounded,
            titulo: 'Não foi possível buscar',
            texto: erro,
          )
        else if (!estado.buscou)
          const EstadoVazio(
            icone: Icons.person_search_outlined,
            titulo: 'Encontre pessoas',
            texto:
                'Digite ao menos ${Limites.minimoCaracteresBusca} letras do nome para buscar.',
          )
        else if (estado.usuarios.isEmpty)
          const EstadoVazio(
            icone: Icons.search_off_rounded,
            titulo: 'Ninguém encontrado',
            texto: 'Confira o nome digitado e tente de novo.',
          )
        else ...<Widget>[
          const SecaoTitulo('Usuários'),
          ...estado.usuarios.map(construaItem),
        ],
      ],
    );
  }
}
