import 'package:chat_app/apresentacao/cubits/autenticacao_cubit.dart';
import 'package:chat_app/apresentacao/cubits/conversas_cubit.dart';
import 'package:chat_app/apresentacao/cubits/conversas_estado.dart';
import 'package:chat_app/apresentacao/telas/tela_busca_usuario.dart';
import 'package:chat_app/apresentacao/telas/tela_chat.dart';
import 'package:chat_app/apresentacao/widgets/avatar_usuario.dart';
import 'package:chat_app/apresentacao/widgets/campo_busca_usuario.dart';
import 'package:chat_app/apresentacao/widgets/estado_vazio.dart';
import 'package:chat_app/apresentacao/widgets/filtros_conversa.dart';
import 'package:chat_app/apresentacao/widgets/item_conversa.dart';
import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:chat_app/dominio/modelos/usuario.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TelaConversas extends StatelessWidget {
  const TelaConversas({super.key, required this.aoAbrirAjustes});

  final VoidCallback aoAbrirAjustes;

  void _abraNovaConversa(BuildContext contexto) {
    Navigator.of(contexto).push(
      MaterialPageRoute<void>(
        builder: (BuildContext contextoRota) =>
            const TelaBuscaUsuario(modo: ModoBusca.novaConversa),
      ),
    );
  }

  @override
  Widget build(BuildContext contexto) {
    final Usuario? usuario = contexto.watch<AutenticacaoCubit>().usuario;
    final ConversasCubit cubit = contexto.read<ConversasCubit>();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        tooltip: 'Nova conversa',
        onPressed: () => _abraNovaConversa(contexto),
        child: const Icon(Icons.edit_outlined),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Conversas',
                      style: Theme.of(contexto).textTheme.headlineSmall,
                    ),
                  ),
                  if (usuario != null)
                    GestureDetector(
                      onTap: aoAbrirAjustes,
                      child: AvatarUsuario(
                        nome: usuario.nomeExibicao,
                        semente: usuario.id,
                        tamanho: 38,
                      ),
                    ),
                ],
              ),
            ),
            CampoBusca(dica: 'Buscar conversas', aoMudar: cubit.altereTermo),
            BlocBuilder<ConversasCubit, ConversasEstado>(
              buildWhen: (ConversasEstado anterior, ConversasEstado atual) =>
                  atual is ConversasCarregadas &&
                  (anterior is! ConversasCarregadas ||
                      anterior.filtro != atual.filtro),
              builder: (BuildContext contextoFiltro, ConversasEstado estado) {
                return FiltrosConversa(
                  selecionado: estado is ConversasCarregadas
                      ? estado.filtro
                      : FiltroConversas.todas,
                  aoSelecionar: cubit.altereFiltro,
                );
              },
            ),
            Expanded(
              child: BlocBuilder<ConversasCubit, ConversasEstado>(
                builder: (BuildContext contextoLista, ConversasEstado estado) {
                  return switch (estado) {
                    ConversasInicial() || ConversasCarregando() => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    ConversasFalha(mensagem: final String mensagem) => _Falha(
                      mensagem: mensagem,
                      aoTentarDeNovo: () => cubit.carregue(usuario?.id ?? ''),
                    ),
                    ConversasCarregadas() => _Lista(
                      estado: estado,
                      usuarioId: usuario?.id ?? '',
                    ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Lista extends StatelessWidget {
  const _Lista({required this.estado, required this.usuarioId});

  final ConversasCarregadas estado;
  final String usuarioId;

  @override
  Widget build(BuildContext contexto) {
    final List<Conversa> conversas = estado.visiveis;

    if (conversas.isEmpty) {
      return ListView(
        children: <Widget>[
          if (estado.conversas.isEmpty)
            const EstadoVazio(
              titulo: 'Nenhuma conversa ainda',
              texto: 'Toque no lápis para começar a conversar com alguém.',
            )
          else
            const EstadoVazio(
              icone: Icons.search_off_rounded,
              titulo: 'Nada por aqui',
              texto: 'Nenhuma conversa corresponde à busca ou ao filtro.',
            ),
        ],
      );
    }

    return RefreshIndicator(
      onRefresh: contexto.read<ConversasCubit>().recarregue,
      child: ListView.builder(
        padding: const EdgeInsets.only(bottom: 96),
        itemCount: conversas.length,
        itemBuilder: (BuildContext contextoItem, int indice) {
          final Conversa conversa = conversas[indice];

          return ItemConversa(
            conversa: conversa,
            usuarioId: usuarioId,
            aoTocar: () => TelaChat.abra(contexto, conversa),
          );
        },
      ),
    );
  }
}

class _Falha extends StatelessWidget {
  const _Falha({required this.mensagem, required this.aoTentarDeNovo});

  final String mensagem;
  final VoidCallback aoTentarDeNovo;

  @override
  Widget build(BuildContext contexto) {
    return ListView(
      children: <Widget>[
        EstadoVazio(
          icone: Icons.wifi_off_rounded,
          titulo: 'Não foi possível carregar',
          texto: mensagem,
        ),
        Center(
          child: TextButton.icon(
            onPressed: aoTentarDeNovo,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Tentar de novo'),
          ),
        ),
      ],
    );
  }
}
