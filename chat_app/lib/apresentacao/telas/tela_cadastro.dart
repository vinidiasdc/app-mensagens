import 'package:chat_app/apresentacao/cubits/autenticacao_cubit.dart';
import 'package:chat_app/apresentacao/cubits/autenticacao_estado.dart';
import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/utilitarios/avisos.dart';
import 'package:chat_app/apresentacao/utilitarios/validadores.dart';
import 'package:chat_app/apresentacao/widgets/botao_carregando.dart';
import 'package:chat_app/apresentacao/widgets/botao_google.dart';
import 'package:chat_app/apresentacao/widgets/campo_texto.dart';
import 'package:chat_app/apresentacao/widgets/forca_senha.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TelaCadastro extends StatefulWidget {
  const TelaCadastro({super.key});

  @override
  State<TelaCadastro> createState() => _TelaCadastroState();
}

class _TelaCadastroState extends State<TelaCadastro> {
  final GlobalKey<FormState> _chaveFormulario = GlobalKey<FormState>();
  final TextEditingController _nomeUsuario = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _senha = TextEditingController();

  void _cadastre() {
    if (!_chaveFormulario.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();
    context.read<AutenticacaoCubit>().cadastre(
      _nomeUsuario.text.trim(),
      _email.text.trim(),
      _senha.text,
    );
  }

  void _aoMudarEstado(BuildContext contexto, AutenticacaoEstado estado) {
    if (estado is AutenticacaoFalha &&
        (ModalRoute.of(contexto)?.isCurrent ?? false)) {
      mostreAviso(contexto, estado.mensagem);
    }
  }

  @override
  void dispose() {
    _nomeUsuario.dispose();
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
          appBar: AppBar(),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Form(
                key: _chaveFormulario,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(
                        'Criar conta',
                        style: Theme.of(contexto).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Escolha um nome de usuário para que seus amigos encontrem você.',
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          color: contexto.cores.textoSuave,
                        ),
                      ),
                      const SizedBox(height: 26),
                      CampoTexto(
                        controlador: _nomeUsuario,
                        rotulo: 'Nome de usuário',
                        dica: 'ana.souza',
                        icone: Icons.alternate_email_rounded,
                        acaoTeclado: TextInputAction.next,
                        dicasPreenchimento: const <String>[
                          AutofillHints.newUsername,
                        ],
                        validador: valideNomeUsuario,
                        habilitado: !carregando,
                      ),
                      const SizedBox(height: 18),
                      CampoTexto(
                        controlador: _email,
                        rotulo: 'E-mail',
                        dica: 'voce@email.com',
                        icone: Icons.mail_outline_rounded,
                        tipoTeclado: TextInputType.emailAddress,
                        acaoTeclado: TextInputAction.next,
                        dicasPreenchimento: const <String>[AutofillHints.email],
                        validador: valideEmail,
                        habilitado: !carregando,
                      ),
                      const SizedBox(height: 18),
                      CampoTexto(
                        controlador: _senha,
                        rotulo: 'Senha',
                        dica: 'Crie uma senha',
                        icone: Icons.lock_outline_rounded,
                        senha: true,
                        acaoTeclado: TextInputAction.done,
                        dicasPreenchimento: const <String>[
                          AutofillHints.newPassword,
                        ],
                        validador: valideNovaSenha,
                        aoMudar: (String valor) => setState(() {}),
                        aoSubmeter: (String valor) => _cadastre(),
                        habilitado: !carregando,
                      ),
                      ForcaSenha(senha: _senha.text),
                      const SizedBox(height: 26),
                      BotaoCarregando(
                        texto: 'Criar conta',
                        carregando: carregando && !carregandoGoogle,
                        aoPressionar: carregando ? null : _cadastre,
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
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
