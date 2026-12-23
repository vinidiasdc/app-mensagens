import 'package:chat_app/apresentacao/cubits/autenticacao_cubit.dart';
import 'package:chat_app/apresentacao/cubits/autenticacao_estado.dart';
import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/telas/tela_cadastro.dart';
import 'package:chat_app/apresentacao/utilitarios/avisos.dart';
import 'package:chat_app/apresentacao/utilitarios/validadores.dart';
import 'package:chat_app/apresentacao/widgets/botao_carregando.dart';
import 'package:chat_app/apresentacao/widgets/botao_google.dart';
import 'package:chat_app/apresentacao/widgets/campo_texto.dart';
import 'package:chat_app/apresentacao/widgets/logo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TelaLogin extends StatefulWidget {
  const TelaLogin({super.key});

  @override
  State<TelaLogin> createState() => _TelaLoginState();
}

class _TelaLoginState extends State<TelaLogin> {
  final GlobalKey<FormState> _chaveFormulario = GlobalKey<FormState>();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _senha = TextEditingController();

  void _entre() {
    if (!_chaveFormulario.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    context.read<AutenticacaoCubit>().entre(_email.text.trim(), _senha.text);
  }

  void _aoMudarEstado(BuildContext contexto, AutenticacaoEstado estado) {
    if (!(ModalRoute.of(contexto)?.isCurrent ?? false)) {
      return;
    }

    final String? mensagem = switch (estado) {
      AutenticacaoFalha(mensagem: final String texto) => texto,
      AutenticacaoNaoAutenticada(mensagem: final String? texto) => texto,
      _ => null,
    };

    if (mensagem != null) {
      mostreAviso(contexto, mensagem);
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext contexto) {
    return BlocConsumer<AutenticacaoCubit, AutenticacaoEstado>(
      listener: _aoMudarEstado,
      builder: (BuildContext contextoEstado, AutenticacaoEstado estado) {
        final bool carregando = estado is AutenticacaoCarregando;
        final bool carregandoGoogle =
            estado is AutenticacaoCarregando && estado.comGoogle;

        return Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext contextoLayout, BoxConstraints limites) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: limites.maxHeight - 48,
                    ),
                    child: Form(
                      key: _chaveFormulario,
                      child: AutofillGroup(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: <Widget>[
                            const Center(child: LogoApp()),
                            const SizedBox(height: 18),
                            Text(
                              'Bem-vindo',
                              textAlign: TextAlign.center,
                              style: Theme.of(
                                contexto,
                              ).textTheme.headlineMedium,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Entre para continuar suas conversas.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 15,
                                color: contexto.cores.textoSuave,
                              ),
                            ),
                            const SizedBox(height: 28),
                            CampoTexto(
                              controlador: _email,
                              rotulo: 'E-mail',
                              dica: 'voce@email.com',
                              icone: Icons.mail_outline_rounded,
                              tipoTeclado: TextInputType.emailAddress,
                              acaoTeclado: TextInputAction.next,
                              dicasPreenchimento: const <String>[
                                AutofillHints.email,
                              ],
                              validador: valideEmail,
                              habilitado: !carregando,
                            ),
                            const SizedBox(height: 18),
                            CampoTexto(
                              controlador: _senha,
                              rotulo: 'Senha',
                              dica: 'Sua senha',
                              icone: Icons.lock_outline_rounded,
                              senha: true,
                              acaoTeclado: TextInputAction.done,
                              dicasPreenchimento: const <String>[
                                AutofillHints.password,
                              ],
                              validador: valideSenhaPreenchida,
                              aoSubmeter: (String valor) => _entre(),
                              habilitado: !carregando,
                            ),
                            const SizedBox(height: 24),
                            BotaoCarregando(
                              texto: 'Entrar',
                              carregando: carregando && !carregandoGoogle,
                              aoPressionar: carregando ? null : _entre,
                            ),
                            const SizedBox(height: 18),
                            Center(
                              child: BotaoGoogle(
                                carregando: carregandoGoogle,
                                aoPressionar: carregando
                                    ? null
                                    : () => contexto
                                          .read<AutenticacaoCubit>()
                                          .entreComGoogle(),
                              ),
                            ),
                            const SizedBox(height: 18),
                            Wrap(
                              alignment: WrapAlignment.center,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: <Widget>[
                                Text(
                                  'Não tem conta?',
                                  style: TextStyle(
                                    color: contexto.cores.textoSuave,
                                  ),
                                ),
                                TextButton(
                                  onPressed: carregando
                                      ? null
                                      : () => Navigator.of(contexto).push(
                                          MaterialPageRoute<void>(
                                            builder:
                                                (BuildContext contextoRota) =>
                                                    const TelaCadastro(),
                                          ),
                                        ),
                                  child: const Text('Cadastre-se'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}
