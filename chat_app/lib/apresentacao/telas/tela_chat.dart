import 'package:chat_app/apresentacao/cubits/autenticacao_cubit.dart';
import 'package:chat_app/apresentacao/cubits/chat_cubit.dart';
import 'package:chat_app/apresentacao/cubits/chat_estado.dart';
import 'package:chat_app/apresentacao/telas/tela_previa_anexo.dart';
import 'package:chat_app/apresentacao/cubits/conversas_cubit.dart';
import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/telas/tela_membros.dart';
import 'package:chat_app/apresentacao/utilitarios/avisos.dart';
import 'package:chat_app/apresentacao/utilitarios/formatador_data.dart';
import 'package:chat_app/apresentacao/widgets/avatar_usuario.dart';
import 'package:chat_app/apresentacao/widgets/bolha_mensagem.dart';
import 'package:chat_app/apresentacao/widgets/compositor_mensagem.dart';
import 'package:chat_app/apresentacao/widgets/envio_em_andamento.dart';
import 'package:chat_app/apresentacao/widgets/estado_vazio.dart';
import 'package:chat_app/apresentacao/widgets/separador_dia.dart';
import 'package:chat_app/dominio/contratos/repositorio_anexos.dart';
import 'package:chat_app/dominio/contratos/repositorio_conversas.dart';
import 'package:chat_app/dominio/contratos/servico_arquivos_locais.dart';
import 'package:chat_app/dominio/contratos/servico_chat.dart';
import 'package:chat_app/dominio/enumeradores/origem_anexo.dart';
import 'package:chat_app/dominio/modelos/arquivo_selecionado.dart';
import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:chat_app/dominio/modelos/mensagem.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TelaChat extends StatelessWidget {
  const TelaChat({super.key, required this.conversa});

  final Conversa conversa;

  static Route<void> crieRota(Conversa conversa) {
    return MaterialPageRoute<void>(
      builder: (BuildContext contextoRota) => TelaChat(conversa: conversa),
    );
  }

  static Future<void> abra(BuildContext contexto, Conversa conversa) {
    return Navigator.of(contexto).push(crieRota(conversa));
  }

  @override
  Widget build(BuildContext contexto) {
    return BlocProvider<ChatCubit>(
      create: (BuildContext contextoCriacao) => ChatCubit(
        conversa: conversa,
        usuarioId: contextoCriacao.read<AutenticacaoCubit>().usuarioId ?? '',
        repositorio: contextoCriacao.read<RepositorioConversas>(),
        repositorioAnexos: contextoCriacao.read<RepositorioAnexos>(),
        servicoArquivos: contextoCriacao.read<ServicoArquivosLocais>(),
        servicoChat: contextoCriacao.read<ServicoChat>(),
      ),
      child: _ConteudoChat(conversa: conversa),
    );
  }
}

class _ConteudoChat extends StatefulWidget {
  const _ConteudoChat({required this.conversa});

  final Conversa conversa;

  @override
  State<_ConteudoChat> createState() => _ConteudoChatState();
}

class _ConteudoChatState extends State<_ConteudoChat> {
  static const double _distanciaParaCarregarMais = 240;

  final ScrollController _rolagem = ScrollController();
  late final ConversasCubit _conversasCubit = context.read<ConversasCubit>();

  @override
  void initState() {
    super.initState();
    _conversasCubit.abra(widget.conversa.id);
    _rolagem.addListener(_aoRolar);
  }

  void _aoRolar() {
    final ScrollPosition posicao = _rolagem.position;

    if (posicao.pixels >=
        posicao.maxScrollExtent - _distanciaParaCarregarMais) {
      context.read<ChatCubit>().carregueAnteriores();
    }
  }

  void _abraMembros() {
    if (!widget.conversa.ehGrupo) {
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (BuildContext contextoRota) =>
            TelaMembros(conversa: widget.conversa),
      ),
    );
  }

  Future<void> _anexe() async {
    final ChatCubit cubit = context.read<ChatCubit>();
    final OrigemAnexo? origem = await showModalBottomSheet<OrigemAnexo>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext contextoFolha) => const _OpcoesAnexo(),
    );

    if (origem == null) {
      return;
    }

    final ArquivoSelecionado? arquivo = await cubit.selecioneAnexo(origem);

    if (arquivo == null || !mounted) {
      return;
    }

    final String? legenda = await TelaPreviaAnexo.abra(
      context,
      arquivo,
      widget.conversa.nome,
    );

    if (legenda != null) {
      cubit.envieAnexo(arquivo, legenda: legenda);
    }
  }

  @override
  void dispose() {
    _conversasCubit.feche(widget.conversa.id);
    _rolagem.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final ChatCubit cubit = contexto.read<ChatCubit>();

    return BlocListener<ChatCubit, ChatEstado>(
      listenWhen: (ChatEstado anterior, ChatEstado atual) =>
          atual.erro != null && anterior.erro != atual.erro,
      listener: (BuildContext contextoOuvinte, ChatEstado estado) {
        mostreAviso(contextoOuvinte, estado.erro!);
        cubit.limpeErro();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: cores.superficie,
          shape: Border(bottom: BorderSide(color: cores.borda)),
          titleSpacing: 0,
          title: InkWell(
            onTap: widget.conversa.ehGrupo ? _abraMembros : null,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: <Widget>[
                  AvatarUsuario(
                    nome: widget.conversa.nome,
                    semente:
                        widget.conversa.interlocutorId ?? widget.conversa.id,
                    ehGrupo: widget.conversa.ehGrupo,
                    tamanho: 38,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: _TituloChat(conversa: widget.conversa)),
                ],
              ),
            ),
          ),
          actions: <Widget>[
            if (widget.conversa.ehGrupo)
              IconButton(
                tooltip: 'Membros do grupo',
                icon: const Icon(Icons.people_alt_outlined),
                onPressed: _abraMembros,
              ),
          ],
        ),
        body: Column(
          children: <Widget>[
            BlocSelector<ChatCubit, ChatEstado, bool>(
              selector: (ChatEstado estado) => estado.conectado,
              builder: (BuildContext contextoConexao, bool conectado) {
                return AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  child: conectado
                      ? const SizedBox(width: double.infinity)
                      : const _AvisoReconectando(),
                );
              },
            ),
            Expanded(
              child: BlocBuilder<ChatCubit, ChatEstado>(
                builder: (BuildContext contextoMensagens, ChatEstado estado) {
                  if (estado.carregando && estado.mensagens.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (estado.mensagens.isEmpty && estado.envios.isEmpty) {
                    return _ConversaVazia(conversa: widget.conversa);
                  }

                  return _ListaMensagens(
                    estado: estado,
                    conversa: widget.conversa,
                    rolagem: _rolagem,
                    ehMinha: cubit.ehMinha,
                  );
                },
              ),
            ),
            CompositorMensagem(aoEnviar: cubit.envie, aoAnexar: _anexe),
          ],
        ),
      ),
    );
  }
}

class _TituloChat extends StatelessWidget {
  const _TituloChat({required this.conversa});

  final Conversa conversa;

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;

    return BlocBuilder<ChatCubit, ChatEstado>(
      buildWhen: (ChatEstado anterior, ChatEstado atual) =>
          anterior.conectado != atual.conectado,
      builder: (BuildContext contextoTitulo, ChatEstado estado) {
        final String? subtitulo = !estado.conectado
            ? 'Reconectando…'
            : conversa.ehGrupo
            ? 'Toque para ver os membros'
            : null;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              conversa.nome,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            if (subtitulo != null)
              Text(
                subtitulo,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: cores.textoSuave,
                ),
              ),
          ],
        );
      },
    );
  }
}

sealed class _ItemChat {
  const _ItemChat();
}

class _ItemDia extends _ItemChat {
  const _ItemDia(this.data);

  final DateTime data;
}

class _ItemMensagem extends _ItemChat {
  const _ItemMensagem({
    required this.mensagem,
    required this.agrupadaComAnterior,
  });

  final Mensagem mensagem;
  final bool agrupadaComAnterior;
}

class _ListaMensagens extends StatelessWidget {
  const _ListaMensagens({
    required this.estado,
    required this.conversa,
    required this.rolagem,
    required this.ehMinha,
  });

  static const Duration _intervaloAgrupamento = Duration(minutes: 5);

  final ChatEstado estado;
  final Conversa conversa;
  final ScrollController rolagem;
  final bool Function(Mensagem mensagem) ehMinha;

  List<_ItemChat> _monteItens() {
    final List<_ItemChat> itens = <_ItemChat>[];
    Mensagem? anterior;

    for (final Mensagem mensagem in estado.mensagens) {
      final Mensagem? ultima = anterior;
      final bool mesmoDia =
          ultima != null && ehMesmoDia(ultima.criadaEm, mensagem.criadaEm);

      if (!mesmoDia) {
        itens.add(_ItemDia(mensagem.criadaEm));
      }

      final bool agrupada =
          ultima != null &&
          mesmoDia &&
          ultima.remetenteId == mensagem.remetenteId &&
          mensagem.criadaEm.difference(ultima.criadaEm) < _intervaloAgrupamento;
      itens.add(
        _ItemMensagem(mensagem: mensagem, agrupadaComAnterior: agrupada),
      );
      anterior = mensagem;
    }

    return itens;
  }

  @override
  Widget build(BuildContext contexto) {
    final List<_ItemChat> itens = _monteItens();
    final List<EnvioAnexo> envios = estado.envios;
    final int total =
        envios.length + itens.length + (estado.carregandoAnteriores ? 1 : 0);

    return ListView.builder(
      controller: rolagem,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      itemCount: total,
      itemBuilder: (BuildContext contextoItem, int indice) {
        if (indice < envios.length) {
          return EnvioEmAndamento(envio: envios[envios.length - 1 - indice]);
        }

        final int posicao = itens.length - 1 - (indice - envios.length);

        if (posicao < 0) {
          return const Padding(
            padding: EdgeInsets.all(12),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.5),
              ),
            ),
          );
        }

        return switch (itens[posicao]) {
          _ItemDia(data: final DateTime data) => SeparadorDia(data: data),
          final _ItemMensagem item => _construaMensagem(contextoItem, item),
        };
      },
    );
  }

  Widget _construaMensagem(BuildContext contexto, _ItemMensagem item) {
    final Mensagem mensagem = item.mensagem;
    final bool minha = ehMinha(mensagem);
    final EdgeInsets espaco = EdgeInsets.only(
      top: item.agrupadaComAnterior ? 2 : 8,
    );

    if (minha || !conversa.ehGrupo) {
      return Padding(
        padding: espaco,
        child: Align(
          alignment: minha ? Alignment.centerRight : Alignment.centerLeft,
          child: BolhaMensagem(
            mensagem: mensagem,
            minha: minha,
            agrupadaComAnterior: item.agrupadaComAnterior,
          ),
        ),
      );
    }

    return Padding(
      padding: espaco,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          if (item.agrupadaComAnterior)
            const SizedBox(width: 28)
          else
            AvatarUsuario(
              nome: mensagem.nomeRemetente,
              semente: mensagem.remetenteId,
              tamanho: 28,
            ),
          const SizedBox(width: 6),
          Flexible(
            child: BolhaMensagem(
              mensagem: mensagem,
              minha: false,
              agrupadaComAnterior: item.agrupadaComAnterior,
              corAutor: item.agrupadaComAnterior
                  ? null
                  : AvatarUsuario.obtenhaCorDestaque(
                      mensagem.remetenteId,
                      Theme.of(contexto).brightness,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OpcoesAnexo extends StatelessWidget {
  const _OpcoesAnexo();

  @override
  Widget build(BuildContext contexto) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: const <Widget>[
            _OpcaoAnexo(
              origem: OrigemAnexo.galeria,
              icone: Icons.photo_library_rounded,
              rotulo: 'Galeria',
              cor: Color(0xFF7C4DFF),
            ),
            _OpcaoAnexo(
              origem: OrigemAnexo.camera,
              icone: Icons.photo_camera_rounded,
              rotulo: 'Câmera',
              cor: Color(0xFFE91E63),
            ),
            _OpcaoAnexo(
              origem: OrigemAnexo.arquivo,
              icone: Icons.insert_drive_file_rounded,
              rotulo: 'Arquivo',
              cor: Color(0xFF1E88E5),
            ),
          ],
        ),
      ),
    );
  }
}

class _OpcaoAnexo extends StatelessWidget {
  const _OpcaoAnexo({
    required this.origem,
    required this.icone,
    required this.rotulo,
    required this.cor,
  });

  final OrigemAnexo origem;
  final IconData icone;
  final String rotulo;
  final Color cor;

  @override
  Widget build(BuildContext contexto) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => Navigator.of(contexto).pop(origem),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            CircleAvatar(
              radius: 28,
              backgroundColor: cor,
              child: Icon(icone, color: Colors.white, size: 26),
            ),
            const SizedBox(height: 8),
            Text(
              rotulo,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConversaVazia extends StatelessWidget {
  const _ConversaVazia({required this.conversa});

  final Conversa conversa;

  @override
  Widget build(BuildContext contexto) {
    return Center(
      child: SingleChildScrollView(
        child: EstadoVazio(
          topo: AvatarUsuario(
            nome: conversa.nome,
            semente: conversa.interlocutorId ?? conversa.id,
            ehGrupo: conversa.ehGrupo,
            tamanho: 84,
          ),
          titulo: conversa.nome,
          texto: conversa.ehGrupo
              ? 'Grupo criado. Mande a primeira mensagem! 👋'
              : 'Diga oi para começar a conversa 👋',
        ),
      ),
    );
  }
}

class _AvisoReconectando extends StatelessWidget {
  const _AvisoReconectando();

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;

    return Container(
      width: double.infinity,
      color: cores.primariaSuave,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const SizedBox(
            width: 12,
            height: 12,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          const SizedBox(width: 8),
          Text(
            'Sem conexão. Reconectando…',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: contexto.esquema.primary,
            ),
          ),
        ],
      ),
    );
  }
}
