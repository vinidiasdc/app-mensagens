import 'package:chat_app/apresentacao/cubits/conversas_cubit.dart';
import 'package:chat_app/apresentacao/cubits/conversas_estado.dart';
import 'package:chat_app/apresentacao/telas/tela_ajustes.dart';
import 'package:chat_app/apresentacao/telas/tela_busca_usuario.dart';
import 'package:chat_app/apresentacao/telas/tela_conversas.dart';
import 'package:chat_app/dominio/modelos/conversa.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TelaInicio extends StatefulWidget {
  const TelaInicio({super.key});

  @override
  State<TelaInicio> createState() => _TelaInicioState();
}

class _TelaInicioState extends State<TelaInicio> {
  static const int _abaConversas = 0;
  static const int _abaAjustes = 2;

  int _abaAtual = _abaConversas;

  void _selecioneAba(int aba) => setState(() => _abaAtual = aba);

  int _conteNaoLidas(ConversasEstado estado) {
    if (estado is! ConversasCarregadas) {
      return 0;
    }

    return estado.conversas
        .where((Conversa conversa) => conversa.naoLidas > 0)
        .length;
  }

  @override
  Widget build(BuildContext contexto) {
    final int naoLidas = context.select<ConversasCubit, int>(
      (ConversasCubit cubit) => _conteNaoLidas(cubit.state),
    );

    return Scaffold(
      body: IndexedStack(
        index: _abaAtual,
        children: <Widget>[
          TelaConversas(aoAbrirAjustes: () => _selecioneAba(_abaAjustes)),
          const TelaBuscaUsuario(modo: ModoBusca.aba),
          const TelaAjustes(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _abaAtual,
        onDestinationSelected: _selecioneAba,
        destinations: <NavigationDestination>[
          NavigationDestination(
            icon: Badge(
              isLabelVisible: naoLidas > 0,
              label: Text('$naoLidas'),
              child: const Icon(Icons.chat_bubble_outline_rounded),
            ),
            selectedIcon: Badge(
              isLabelVisible: naoLidas > 0,
              label: Text('$naoLidas'),
              child: const Icon(Icons.chat_bubble_rounded),
            ),
            label: 'Conversas',
          ),
          const NavigationDestination(
            icon: Icon(Icons.people_alt_outlined),
            selectedIcon: Icon(Icons.people_alt_rounded),
            label: 'Contatos',
          ),
          const NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings_rounded),
            label: 'Ajustes',
          ),
        ],
      ),
    );
  }
}
