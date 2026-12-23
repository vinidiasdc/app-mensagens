import 'package:chat_app/apresentacao/cubits/autenticacao_cubit.dart';
import 'package:chat_app/apresentacao/cubits/busca_usuarios_cubit.dart';
import 'package:chat_app/apresentacao/cubits/busca_usuarios_estado.dart';
import 'package:chat_app/apresentacao/cubits/conversas_cubit.dart';
import 'package:chat_app/apresentacao/cubits/novo_grupo_cubit.dart';
import 'package:chat_app/apresentacao/cubits/novo_grupo_estado.dart';
import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/telas/tela_chat.dart';
import 'package:chat_app/apresentacao/utilitarios/avisos.dart';
import 'package:chat_app/apresentacao/utilitarios/texto.dart';
import 'package:chat_app/apresentacao/widgets/avatar_usuario.dart';
import 'package:chat_app/apresentacao/widgets/botao_carregando.dart';
import 'package:chat_app/apresentacao/widgets/campo_busca_usuario.dart';
import 'package:chat_app/apresentacao/widgets/item_usuario.dart';
import 'package:chat_app/apresentacao/widgets/lista_usuarios.dart';
import 'package:chat_app/dominio/constantes/limites.dart';
import 'package:chat_app/dominio/contratos/repositorio_conversas.dart';
import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:chat_app/dominio/modelos/usuario.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TelaNovoGrupo extends StatelessWidget {
  const TelaNovoGrupo({super.key});

  @override
  Widget build(BuildContext contexto) {
    final RepositorioConversas repositorio = contexto
        .read<RepositorioConversas>();
    final String? usuarioId = contexto.read<AutenticacaoCubit>().usuarioId;

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<NovoGrupoCubit>(
          create: (BuildContext contextoCriacao) =>
              NovoGrupoCubit(repositorio: repositorio),
        ),
        BlocProvider<BuscaUsuariosCubit>(
          create: (BuildContext contextoCriacao) => BuscaUsuariosCubit(
            repositorio: repositorio,
            idsIgnorados: <String>{?usuarioId},
          ),
        ),
      ],
      child: const _ConteudoNovoGrupo(),
    );
  }
}

class _ConteudoNovoGrupo extends StatelessWidget {
  const _ConteudoNovoGrupo();

  Future<void> _crie(BuildContext contexto) async {
    final NavigatorState navegador = Navigator.of(contexto);
    final ConversasCubit conversasCubit = contexto.read<ConversasCubit>();
    final Conversa? grupo = await contexto.read<NovoGrupoCubit>().crie();

    if (grupo == null) {
      return;
    }

    await conversasCubit.recarregue();
    navegador
      ..popUntil((Route<dynamic> rota) => rota.isFirst)
      ..push(TelaChat.crieRota(grupo));
  }

  @override
  Widget build(BuildContext contexto) {
    final NovoGrupoCubit cubit = contexto.read<NovoGrupoCubit>();
    final CoresChat cores = contexto.cores;

    return BlocListener<NovoGrupoCubit, NovoGrupoEstado>(
      listenWhen: (NovoGrupoEstado anterior, NovoGrupoEstado atual) =>
          atual.erro != null && anterior.erro != atual.erro,
      listener: (BuildContext contextoOuvinte, NovoGrupoEstado estado) {
        mostreAviso(contextoOuvinte, estado.erro!);
        cubit.limpeErro();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Novo grupo')),
        body: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: cores.primariaSuave,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      Icons.people_alt_outlined,
                      color: contexto.esquema.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: TextField(
                      onChanged: cubit.altereNome,
                      textCapitalization: TextCapitalization.sentences,
                      inputFormatters: <TextInputFormatter>[
                        LengthLimitingTextInputFormatter(
                          Limites.maximoCaracteresNomeGrupo,
                        ),
                      ],
                      decoration: const InputDecoration(
                        hintText: 'Nome do grupo',
                      ),
                    ),
                  ),
                ],
              ),
            ),
            BlocBuilder<NovoGrupoCubit, NovoGrupoEstado>(
              buildWhen: (NovoGrupoEstado anterior, NovoGrupoEstado atual) =>
                  anterior.selecionados != atual.selecionados,
              builder: (BuildContext contextoSelecao, NovoGrupoEstado estado) {
                if (estado.selecionados.isEmpty) {
                  return const SizedBox.shrink();
                }

                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: estado.selecionados
                          .map(
                            (Usuario usuario) => _ChipParticipante(
                              usuario: usuario,
                              aoRemover: () =>
                                  cubit.alterneParticipante(usuario),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                );
              },
            ),
            CampoBusca(
              dica: 'Adicionar participantes',
              aoMudar: contexto.read<BuscaUsuariosCubit>().altereTermo,
            ),
            Expanded(
              child: BlocBuilder<NovoGrupoCubit, NovoGrupoEstado>(
                builder: (BuildContext contextoGrupo, NovoGrupoEstado grupo) {
                  return BlocBuilder<BuscaUsuariosCubit, BuscaUsuariosEstado>(
                    builder:
                        (
                          BuildContext contextoBusca,
                          BuscaUsuariosEstado busca,
                        ) {
                          return ListaUsuarios(
                            estado: busca,
                            construaItem: (Usuario usuario) => ItemUsuario(
                              id: usuario.id,
                              nomeExibicao: usuario.nomeExibicao,
                              nomeUsuario: usuario.nomeUsuario,
                              tamanhoAvatar: 40,
                              aoTocar: () => cubit.alterneParticipante(usuario),
                              acessorio: _Marcador(
                                marcado: grupo.estaSelecionado(usuario),
                              ),
                            ),
                          );
                        },
                  );
                },
              ),
            ),
            BlocBuilder<NovoGrupoCubit, NovoGrupoEstado>(
              builder: (BuildContext contextoRodape, NovoGrupoEstado estado) {
                final int quantidade = estado.selecionados.length;
                final String texto = quantidade == 0
                    ? 'Selecione participantes'
                    : 'Criar grupo · $quantidade participante${quantidade > 1 ? 's' : ''}';

                return SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                    child: BotaoCarregando(
                      texto: texto,
                      carregando: estado.criando,
                      aoPressionar: estado.podeCriar
                          ? () => _crie(contexto)
                          : null,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _ChipParticipante extends StatelessWidget {
  const _ChipParticipante({required this.usuario, required this.aoRemover});

  final Usuario usuario;
  final VoidCallback aoRemover;

  @override
  Widget build(BuildContext contexto) {
    final Color primaria = contexto.esquema.primary;

    return Material(
      color: contexto.cores.primariaSuave,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: aoRemover,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              AvatarUsuario(
                nome: usuario.nomeExibicao,
                semente: usuario.id,
                tamanho: 24,
              ),
              const SizedBox(width: 6),
              Text(
                obtenhaPrimeiroNome(usuario.nomeExibicao),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: primaria,
                ),
              ),
              const SizedBox(width: 4),
              Icon(Icons.close_rounded, size: 14, color: primaria),
            ],
          ),
        ),
      ),
    );
  }
}

class _Marcador extends StatelessWidget {
  const _Marcador({required this.marcado});

  final bool marcado;

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: marcado ? cores.preenchimento : Colors.transparent,
        border: Border.all(
          color: marcado ? cores.preenchimento : cores.borda,
          width: 2,
        ),
      ),
      child: marcado
          ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
          : null,
    );
  }
}
