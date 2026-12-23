import 'package:chat_app/aplicativo.dart';
import 'package:chat_app/apresentacao/cubits/autenticacao_cubit.dart';
import 'package:chat_app/apresentacao/cubits/conversas_cubit.dart';
import 'package:chat_app/apresentacao/cubits/tema_cubit.dart';
import 'package:chat_app/dependencias.dart';
import 'package:chat_app/dominio/contratos/repositorio_anexos.dart';
import 'package:chat_app/dominio/contratos/repositorio_conversas.dart';
import 'package:chat_app/dominio/contratos/servico_arquivos_locais.dart';
import 'package:chat_app/dominio/contratos/servico_chat.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RaizAplicativo extends StatefulWidget {
  const RaizAplicativo({super.key, required this.dependencias});

  final Dependencias dependencias;

  @override
  State<RaizAplicativo> createState() => _RaizAplicativoState();
}

class _RaizAplicativoState extends State<RaizAplicativo> {
  late final AutenticacaoCubit _autenticacaoCubit = AutenticacaoCubit(
    repositorio: widget.dependencias.repositorioAutenticacao,
    servicoChat: widget.dependencias.servicoChat,
  );
  late final ConversasCubit _conversasCubit = ConversasCubit(
    repositorio: widget.dependencias.repositorioConversas,
    servicoChat: widget.dependencias.servicoChat,
  );
  final TemaCubit _temaCubit = TemaCubit();

  @override
  void initState() {
    super.initState();
    widget.dependencias.servicoHttp.aoSessaoExpirar = _autenticacaoCubit.expire;
    _autenticacaoCubit.inicie();
  }

  @override
  void dispose() {
    _autenticacaoCubit.close();
    _conversasCubit.close();
    _temaCubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext contexto) {
    return MultiRepositoryProvider(
      providers: <RepositoryProvider<Object>>[
        RepositoryProvider<RepositorioConversas>.value(
          value: widget.dependencias.repositorioConversas,
        ),
        RepositoryProvider<ServicoChat>.value(
          value: widget.dependencias.servicoChat,
        ),
        RepositoryProvider<RepositorioAnexos>.value(
          value: widget.dependencias.repositorioAnexos,
        ),
        RepositoryProvider<ServicoArquivosLocais>.value(
          value: widget.dependencias.servicoArquivosLocais,
        ),
      ],
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<AutenticacaoCubit>.value(value: _autenticacaoCubit),
          BlocProvider<ConversasCubit>.value(value: _conversasCubit),
          BlocProvider<TemaCubit>.value(value: _temaCubit),
        ],
        child: const AplicativoChat(),
      ),
    );
  }
}
