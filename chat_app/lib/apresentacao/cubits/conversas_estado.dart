import 'package:chat_app/dominio/modelos/conversa.dart';

enum FiltroConversas { todas, naoLidas, grupos }

sealed class ConversasEstado {
  const ConversasEstado();
}

class ConversasInicial extends ConversasEstado {
  const ConversasInicial();
}

class ConversasCarregando extends ConversasEstado {
  const ConversasCarregando();
}

class ConversasCarregadas extends ConversasEstado {
  const ConversasCarregadas({
    required this.conversas,
    this.filtro = FiltroConversas.todas,
    this.termo = '',
  });

  final List<Conversa> conversas;
  final FiltroConversas filtro;
  final String termo;

  List<Conversa> get visiveis {
    final String busca = termo.trim().toLowerCase();

    return conversas.where((Conversa conversa) {
      final bool atendeFiltro = switch (filtro) {
        FiltroConversas.todas => true,
        FiltroConversas.naoLidas => conversa.naoLidas > 0,
        FiltroConversas.grupos => conversa.ehGrupo,
      };

      return atendeFiltro && conversa.nome.toLowerCase().contains(busca);
    }).toList();
  }

  ConversasCarregadas copie({
    List<Conversa>? conversas,
    FiltroConversas? filtro,
    String? termo,
  }) {
    return ConversasCarregadas(
      conversas: conversas ?? this.conversas,
      filtro: filtro ?? this.filtro,
      termo: termo ?? this.termo,
    );
  }
}

class ConversasFalha extends ConversasEstado {
  const ConversasFalha(this.mensagem);

  final String mensagem;
}
