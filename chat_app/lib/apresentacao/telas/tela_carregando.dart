import 'package:chat_app/apresentacao/tema/cores_chat.dart';
import 'package:chat_app/apresentacao/widgets/logo_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TelaCarregando extends StatefulWidget {
  const TelaCarregando({super.key});

  @override
  State<TelaCarregando> createState() => _TelaCarregandoState();
}

class _TelaCarregandoState extends State<TelaCarregando>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controlador = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  )..repeat(reverse: true);

  late final Animation<double> _escala = Tween<double>(
    begin: 1,
    end: 1.08,
  ).animate(CurvedAnimation(parent: _controlador, curve: Curves.easeInOut));

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext contexto) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: contexto.cores.preenchimento,
        body: Center(
          child: ScaleTransition(
            scale: _escala,
            child: const LogoApp(tamanho: 88, translucido: true),
          ),
        ),
      ),
    );
  }
}
