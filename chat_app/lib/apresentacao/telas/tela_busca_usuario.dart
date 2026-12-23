import 'package:chat_app/apresentacao/cubits/autenticacao_cubit.dart';
import 'package:chat_app/apresentacao/cubits/busca_usuarios_cubit.dart';
import 'package:chat_app/apresentacao/cubits/busca_usuarios_estado.dart';
import 'package:chat_app/apresentacao/cubits/conversas_cubit.dart';
import 'package:chat_app/apresentacao/telas/tela_chat.dart';
import 'package:chat_app/apresentacao/telas/tela_novo_grupo.dart';
import 'package:chat_app/apresentacao/utilitarios/avisos.dart';
import 'package:chat_app/apresentacao/widgets/campo_busca_usuario.dart';
import 'package:chat_app/apresentacao/widgets/item_usuario.dart';
import 'package:chat_app/apresentacao/widgets/lista_usuarios.dart';
import 'package:chat_app/dominio/contratos/repositorio_conversas.dart';
import 'package:chat_app/dominio/excecoes/excecao_aplicacao.dart';
import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:chat_app/dominio/modelos/usuario.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum ModoBusca { aba, novaConversa, selecao }

class TelaBuscaUsuario extends StatelessWidget {
  const TelaBuscaUsuario({
    super.key,
    required this.modo,
    this.idsIgnorados = const <String>{},
  });

  final ModoBusca modo;
  final Set<String> idsIgnorados;

  @override
  Widget build(BuildContext contexto) {
    final String? usuarioId = contexto.read<AutenticacaoCubit>().usuarioId;

    return BlocProvider<BuscaUsuariosCubit>(
      create: (BuildContext contextoCriacao) => BuscaUsuariosCubit(
        repositorio: contextoCriacao.read<RepositorioConversas>(),
        idsIgnorados: <String>{...idsIgnorados, ?usuarioId},
      ),
      child: _ConteudoBusca(modo: modo),
    );
  }
}

class _ConteudoBusca extends StatefulWidget {
  const _ConteudoBusca({required this.modo});

  final ModoBusca modo;

  @override
  State<_ConteudoBusca> createState() => _ConteudoBuscaState();
}

class _ConteudoBuscaState extends State<_ConteudoBusca> {
  bool _abrindo = false;

  String get _titulo => switch (widget.modo) {
    ModoBusca.aba => 'Contatos',
    ModoBusca.novaConversa => 'Nova conversa',
    ModoBusca.selecao => 'Adicionar participante',
  };

  Future<void> _aoTocarUsuario(Usuario usuario) async {
    if (widget.modo == ModoBusca.selecao) {
      Navigator.of(context).pop(usuario);
      return;
    }

    if (_abrindo) {
      return;
    }

    setState(() => _abrindo = true);
    final RepositorioConversas repositorio = context
        .read<RepositorioConversas>();
    final ConversasCubit conversasCubit = context.read<ConversasCubit>();

    try {
      final Conversa conversa = await repositorio.abraPrivada(usuario.id);
      await conversasCubit.recarregue();

      if (!mounted) {
        return;
      }

      if (widget.modo == ModoBusca.novaConversa) {
        Navigator.of(context).pop();
      }

      await TelaChat.abra(context, conversa);
    } on ExcecaoAplicacao catch (erro) {
      if (mounted) {
        mostreAviso(context, erro.mensagem);
      }
    } finally {
      if (mounted) {
        setState(() => _abrindo = false);
      }
    }
  }

  void _abraNovoGrupo() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext contextoRota) => const TelaNovoGrupo(),
      ),
    );
  }

  @override
  Widget build(BuildContext contexto) {
    final bool ehAba = widget.modo == ModoBusca.aba;

    return Scaffold(
      appBar: ehAba ? null : AppBar(title: Text(_titulo)),
      body: SafeArea(
        top: ehAba,
        bottom: false,
        child: Column(
          children: <Widget>[
            if (ehAba)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _titulo,
                    style: Theme.of(contexto).textTheme.headlineSmall,
                  ),
                ),
              ),
            CampoBusca(
              dica: 'Buscar por nome',
              autofoco: !ehAba,
              aoMudar: contexto.read<BuscaUsuariosCubit>().altereTermo,
            ),
            if (_abrindo) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: BlocBuilder<BuscaUsuariosCubit, BuscaUsuariosEstado>(
                builder:
                    (BuildContext contextoLista, BuscaUsuariosEstado estado) {
                      return ListaUsuarios(
                        estado: estado,
                        cabecalho: <Widget>[
                          if (widget.modo != ModoBusca.selecao)
                            ItemAcao(
                              icone: Icons.group_add_outlined,
                              titulo: 'Novo grupo',
                              aoTocar: _abraNovoGrupo,
                            ),
                        ],
                        construaItem: (Usuario usuario) => ItemUsuario(
                          id: usuario.id,
                          nomeExibicao: usuario.nomeExibicao,
                          nomeUsuario: usuario.nomeUsuario,
                          aoTocar: () => _aoTocarUsuario(usuario),
                        ),
                      );
                    },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
