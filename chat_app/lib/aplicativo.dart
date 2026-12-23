import 'package:chat_app/apresentacao/cubits/autenticacao_cubit.dart';
import 'package:chat_app/apresentacao/cubits/autenticacao_estado.dart';
import 'package:chat_app/apresentacao/cubits/conversas_cubit.dart';
import 'package:chat_app/apresentacao/cubits/tema_cubit.dart';
import 'package:chat_app/apresentacao/tema/tema_app.dart';
import 'package:chat_app/apresentacao/telas/tela_carregando.dart';
import 'package:chat_app/apresentacao/telas/tela_inicio.dart';
import 'package:chat_app/apresentacao/telas/tela_login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AplicativoChat extends StatefulWidget {
  const AplicativoChat({super.key});

  @override
  State<AplicativoChat> createState() => _AplicativoChatState();
}

class _AplicativoChatState extends State<AplicativoChat> {
  final GlobalKey<NavigatorState> _chaveNavegador = GlobalKey<NavigatorState>();

  void _aoMudarAutenticacao(BuildContext contexto, AutenticacaoEstado estado) {
    if (estado is AutenticacaoAutenticada) {
      contexto.read<ConversasCubit>().carregue(estado.sessao.usuario.id);
      _volteParaRaiz();
    } else if (estado is AutenticacaoNaoAutenticada) {
      contexto.read<ConversasCubit>().limpe();
      _volteParaRaiz();
    }
  }

  void _volteParaRaiz() {
    _chaveNavegador.currentState?.popUntil(
      (Route<dynamic> rota) => rota.isFirst,
    );
  }

  @override
  Widget build(BuildContext contexto) {
    final ThemeMode modoTema = contexto.watch<TemaCubit>().state;

    return MaterialApp(
      title: 'Mensagens',
      debugShowCheckedModeBanner: false,
      navigatorKey: _chaveNavegador,
      theme: TemaApp.crieClaro(),
      darkTheme: TemaApp.crieEscuro(),
      themeMode: modoTema,
      builder: (BuildContext contextoApp, Widget? filho) {
        return BlocListener<AutenticacaoCubit, AutenticacaoEstado>(
          listener: _aoMudarAutenticacao,
          child: filho ?? const SizedBox.shrink(),
        );
      },
      home: BlocBuilder<AutenticacaoCubit, AutenticacaoEstado>(
        buildWhen: (AutenticacaoEstado anterior, AutenticacaoEstado atual) =>
            anterior.runtimeType != atual.runtimeType,
        builder: (BuildContext contextoHome, AutenticacaoEstado estado) {
          final Widget tela = switch (estado) {
            AutenticacaoInicial() => const TelaCarregando(),
            AutenticacaoAutenticada() => const TelaInicio(),
            AutenticacaoCarregando() ||
            AutenticacaoNaoAutenticada() ||
            AutenticacaoFalha() => const TelaLogin(),
          };

          return AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            child: KeyedSubtree(
              key: ValueKey<Type>(tela.runtimeType),
              child: tela,
            ),
          );
        },
      ),
    );
  }
}
