import 'package:chat_app/apresentacao/cubits/autenticacao_cubit.dart';
import 'package:chat_app/apresentacao/cubits/membros_cubit.dart';
import 'package:chat_app/apresentacao/cubits/membros_estado.dart';
import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/telas/tela_busca_usuario.dart';
import 'package:chat_app/apresentacao/utilitarios/avisos.dart';
import 'package:chat_app/apresentacao/widgets/avatar_usuario.dart';
import 'package:chat_app/apresentacao/widgets/item_usuario.dart';
import 'package:chat_app/apresentacao/widgets/secao_titulo.dart';
import 'package:chat_app/dominio/contratos/repositorio_conversas.dart';
import 'package:chat_app/dominio/enumeradores/funcao_membro.dart';
import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:chat_app/dominio/modelos/membro.dart';
import 'package:chat_app/dominio/modelos/usuario.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TelaMembros extends StatelessWidget {
  const TelaMembros({super.key, required this.conversa});

  final Conversa conversa;

  @override
  Widget build(BuildContext contexto) {
    return BlocProvider<MembrosCubit>(
      create: (BuildContext contextoCriacao) => MembrosCubit(
        conversaId: conversa.id,
        repositorio: contextoCriacao.read<RepositorioConversas>(),
      ),
      child: _ConteudoMembros(conversa: conversa),
    );
  }
}

class _ConteudoMembros extends StatelessWidget {
  const _ConteudoMembros({required this.conversa});

  final Conversa conversa;

  Future<void> _adicione(BuildContext contexto, List<Membro> membros) async {
    final MembrosCubit cubit = contexto.read<MembrosCubit>();
    final Usuario? escolhido = await Navigator.of(contexto).push<Usuario>(
      MaterialPageRoute<Usuario>(
        builder: (BuildContext contextoRota) => TelaBuscaUsuario(
          modo: ModoBusca.selecao,
          idsIgnorados: membros
              .map((Membro membro) => membro.usuarioId)
              .toSet(),
        ),
      ),
    );

    if (escolhido != null) {
      await cubit.adicione(escolhido.id);
    }
  }

  Future<void> _remova(BuildContext contexto, Membro membro) async {
    final MembrosCubit cubit = contexto.read<MembrosCubit>();
    final bool confirmado = await confirme(
      contexto,
      titulo: 'Remover participante',
      texto: 'Remover ${membro.nomeExibicao} do grupo "${conversa.nome}"?',
      confirmar: 'Remover',
    );

    if (confirmado) {
      await cubit.remova(membro.usuarioId);
    }
  }

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final String usuarioId = contexto.read<AutenticacaoCubit>().usuarioId ?? '';
    final bool ehCriador = conversa.criadoPor == usuarioId;

    return BlocConsumer<MembrosCubit, MembrosEstado>(
      listenWhen: (MembrosEstado anterior, MembrosEstado atual) =>
          atual.erro != null && anterior.erro != atual.erro,
      listener: (BuildContext contextoOuvinte, MembrosEstado estado) {
        mostreAviso(contextoOuvinte, estado.erro!);
        contextoOuvinte.read<MembrosCubit>().limpeErro();
      },
      builder: (BuildContext contextoEstado, MembrosEstado estado) {
        final int total = estado.membros.length;

        return Scaffold(
          appBar: AppBar(backgroundColor: cores.superficie),
          body: ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: <Widget>[
              Container(
                color: cores.superficie,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
                child: Column(
                  children: <Widget>[
                    AvatarUsuario(
                      nome: conversa.nome,
                      semente: conversa.id,
                      ehGrupo: true,
                      tamanho: 92,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      conversa.nome,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      estado.carregando
                          ? 'Grupo'
                          : 'Grupo · $total membros${ehCriador ? ' · criado por você' : ''}',
                      style: TextStyle(fontSize: 13, color: cores.textoSuave),
                    ),
                    if (ehCriador) ...<Widget>[
                      const SizedBox(height: 16),
                      _AcaoRapida(
                        icone: Icons.person_add_alt_1_outlined,
                        rotulo: 'Adicionar',
                        aoTocar: () => _adicione(contexto, estado.membros),
                      ),
                    ],
                  ],
                ),
              ),
              Divider(color: cores.borda),
              if (estado.carregando)
                const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: CircularProgressIndicator()),
                )
              else ...<Widget>[
                SecaoTitulo('$total membros'),
                if (ehCriador)
                  ItemAcao(
                    icone: Icons.person_add_alt_1_outlined,
                    titulo: 'Adicionar participante',
                    aoTocar: () => _adicione(contexto, estado.membros),
                  ),
                ...estado.membros.map((Membro membro) {
                  final bool souEu = membro.usuarioId == usuarioId;

                  return ItemUsuario(
                    id: membro.usuarioId,
                    nomeExibicao: membro.nomeExibicao,
                    titulo: souEu ? '${membro.nomeExibicao} (você)' : null,
                    nomeUsuario: membro.nomeUsuario,
                    tamanhoAvatar: 40,
                    acessorio: membro.funcao == FuncaoMembro.administrador
                        ? const _EtiquetaAdministrador()
                        : ehCriador && !souEu
                        ? IconButton(
                            tooltip: 'Remover do grupo',
                            icon: Icon(
                              Icons.close_rounded,
                              color: cores.textoFraco,
                            ),
                            onPressed: () => _remova(contexto, membro),
                          )
                        : null,
                  );
                }),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _AcaoRapida extends StatelessWidget {
  const _AcaoRapida({
    required this.icone,
    required this.rotulo,
    required this.aoTocar,
  });

  final IconData icone;
  final String rotulo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext contexto) {
    final Color primaria = contexto.esquema.primary;

    return Material(
      color: contexto.cores.superficieSecundaria,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: aoTocar,
        child: SizedBox(
          width: 96,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: <Widget>[
                Icon(icone, color: primaria),
                const SizedBox(height: 6),
                Text(
                  rotulo,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: primaria,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EtiquetaAdministrador extends StatelessWidget {
  const _EtiquetaAdministrador();

  @override
  Widget build(BuildContext contexto) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: contexto.cores.primariaSuave,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'Administrador',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: contexto.esquema.primary,
        ),
      ),
    );
  }
}
