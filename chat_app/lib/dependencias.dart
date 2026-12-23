import 'package:chat_app/dominio/contratos/repositorio_anexos.dart';
import 'package:chat_app/dominio/contratos/repositorio_autenticacao.dart';
import 'package:chat_app/dominio/contratos/repositorio_conversas.dart';
import 'package:chat_app/dominio/contratos/servico_arquivos_locais.dart';
import 'package:chat_app/dominio/contratos/servico_chat.dart';
import 'package:chat_app/infraestrutura/configuracao/configuracao_app.dart';
import 'package:chat_app/infraestrutura/repositorios/repositorio_anexos_api.dart';
import 'package:chat_app/infraestrutura/repositorios/repositorio_autenticacao_api.dart';
import 'package:chat_app/infraestrutura/repositorios/repositorio_conversas_api.dart';
import 'package:chat_app/infraestrutura/servicos/servico_armazenamento.dart';
import 'package:chat_app/infraestrutura/servicos/servico_arquivos_dispositivo.dart';
import 'package:chat_app/infraestrutura/servicos/servico_chat_signalr.dart';
import 'package:chat_app/infraestrutura/servicos/servico_google.dart';
import 'package:chat_app/infraestrutura/servicos/servico_http.dart';

class Dependencias {
  const Dependencias({
    required this.servicoHttp,
    required this.repositorioAutenticacao,
    required this.repositorioConversas,
    required this.servicoChat,
    required this.repositorioAnexos,
    required this.servicoArquivosLocais,
  });

  factory Dependencias.crie() {
    final ServicoHttp servicoHttp = ServicoHttp(
      urlBase: ConfiguracaoApp.urlBase,
    );

    return Dependencias(
      servicoHttp: servicoHttp,
      servicoChat: ServicoChatSignalR(urlBase: ConfiguracaoApp.urlBase),
      repositorioConversas: RepositorioConversasApi(servicoHttp: servicoHttp),
      repositorioAnexos: RepositorioAnexosApi(servicoHttp: servicoHttp),
      servicoArquivosLocais: ServicoArquivosDispositivo(),
      repositorioAutenticacao: RepositorioAutenticacaoApi(
        servicoHttp: servicoHttp,
        servicoArmazenamento: ServicoArmazenamento(),
        servicoGoogle: ServicoGoogle(
          serverClientId: ConfiguracaoApp.googleServerClientId,
        ),
      ),
    );
  }

  final ServicoHttp servicoHttp;
  final RepositorioAutenticacao repositorioAutenticacao;
  final RepositorioConversas repositorioConversas;
  final ServicoChat servicoChat;
  final RepositorioAnexos repositorioAnexos;
  final ServicoArquivosLocais servicoArquivosLocais;
}
