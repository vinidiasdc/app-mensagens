import 'package:chat_app/dominio/modelos/membro.dart';

class MembrosEstado {
  const MembrosEstado({
    this.membros = const <Membro>[],
    this.carregando = true,
    this.erro,
  });

  final List<Membro> membros;
  final bool carregando;
  final String? erro;

  MembrosEstado copie({
    List<Membro>? membros,
    bool? carregando,
    String? erro,
    bool limpeErro = false,
  }) {
    return MembrosEstado(
      membros: membros ?? this.membros,
      carregando: carregando ?? this.carregando,
      erro: limpeErro ? null : (erro ?? this.erro),
    );
  }
}
