import 'package:chat_app/apresentacao/cubits/autenticacao_cubit.dart';
import 'package:chat_app/apresentacao/cubits/tema_cubit.dart';
import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/utilitarios/avisos.dart';
import 'package:chat_app/apresentacao/widgets/avatar_usuario.dart';
import 'package:chat_app/apresentacao/widgets/secao_titulo.dart';
import 'package:chat_app/dominio/modelos/usuario.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TelaAjustes extends StatelessWidget {
  const TelaAjustes({super.key});

  Future<void> _saia(BuildContext contexto) async {
    final AutenticacaoCubit cubit = contexto.read<AutenticacaoCubit>();
    final bool confirmado = await confirme(
      contexto,
      titulo: 'Sair da conta',
      texto: 'Você precisará entrar novamente para ver suas conversas.',
      confirmar: 'Sair',
    );

    if (confirmado) {
      await cubit.saia();
    }
  }

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;
    final Usuario? usuario = contexto.watch<AutenticacaoCubit>().usuario;
    final bool modoEscuro = contexto.watch<TemaCubit>().modoEscuro;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Text(
                'Ajustes',
                style: Theme.of(contexto).textTheme.headlineSmall,
              ),
            ),
            if (usuario != null)
              _Cartao(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: <Widget>[
                      AvatarUsuario(
                        nome: usuario.nomeExibicao,
                        semente: usuario.id,
                        tamanho: 64,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              usuario.nomeExibicao,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '@${usuario.nomeUsuario}',
                              style: TextStyle(
                                fontSize: 14,
                                color: cores.textoSuave,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SecaoTitulo('Aparência'),
            _Cartao(
              child: _LinhaAjuste(
                icone: Icons.dark_mode_outlined,
                corIcone: cores.preenchimento,
                titulo: 'Modo escuro',
                subtitulo: modoEscuro ? 'Ativado' : 'Desativado',
                aoTocar: () =>
                    contexto.read<TemaCubit>().alterneModoEscuro(!modoEscuro),
                acessorio: Switch(
                  value: modoEscuro,
                  onChanged: contexto.read<TemaCubit>().alterneModoEscuro,
                ),
              ),
            ),
            const SecaoTitulo('Conta'),
            _Cartao(
              child: _LinhaAjuste(
                icone: Icons.logout_rounded,
                corIcone: contexto.esquema.error,
                titulo: 'Sair da conta',
                corTitulo: contexto.esquema.error,
                aoTocar: () => _saia(contexto),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Text(
                'Mensagens · versão 1.0.0',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: cores.textoFraco),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cartao extends StatelessWidget {
  const _Cartao({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext contexto) {
    final CoresChat cores = contexto.cores;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: cores.superficie,
        borderRadius: BorderRadius.circular(18),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: cores.sombra,
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

class _LinhaAjuste extends StatelessWidget {
  const _LinhaAjuste({
    required this.icone,
    required this.corIcone,
    required this.titulo,
    required this.aoTocar,
    this.subtitulo,
    this.corTitulo,
    this.acessorio,
  });

  final IconData icone;
  final Color corIcone;
  final String titulo;
  final VoidCallback aoTocar;
  final String? subtitulo;
  final Color? corTitulo;
  final Widget? acessorio;

  @override
  Widget build(BuildContext contexto) {
    final String? subtitulo = this.subtitulo;
    final Widget? acessorio = this.acessorio;

    return InkWell(
      onTap: aoTocar,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: corIcone,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icone, color: Colors.white, size: 19),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: corTitulo,
                    ),
                  ),
                  if (subtitulo != null)
                    Text(
                      subtitulo,
                      style: TextStyle(
                        fontSize: 13,
                        color: contexto.cores.textoSuave,
                      ),
                    ),
                ],
              ),
            ),
            ?acessorio,
          ],
        ),
      ),
    );
  }
}
