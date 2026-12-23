import 'package:chat_app/dominio/modelos/sessao.dart';

sealed class AutenticacaoEstado {
  const AutenticacaoEstado();
}

class AutenticacaoInicial extends AutenticacaoEstado {
  const AutenticacaoInicial();
}

class AutenticacaoCarregando extends AutenticacaoEstado {
  const AutenticacaoCarregando({this.comGoogle = false});

  final bool comGoogle;
}

class AutenticacaoAutenticada extends AutenticacaoEstado {
  const AutenticacaoAutenticada(this.sessao);

  final Sessao sessao;
}

class AutenticacaoNaoAutenticada extends AutenticacaoEstado {
  const AutenticacaoNaoAutenticada({this.mensagem});

  final String? mensagem;
}

class AutenticacaoFalha extends AutenticacaoEstado {
  const AutenticacaoFalha(this.mensagem);

  final String mensagem;
}
