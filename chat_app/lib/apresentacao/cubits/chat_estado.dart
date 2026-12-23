import 'package:chat_app/dominio/modelos/mensagem.dart';

class EnvioAnexo {
  const EnvioAnexo({
    required this.id,
    required this.nome,
    required this.ehImagem,
    this.progresso = 0,
  });

  final String id;
  final String nome;
  final bool ehImagem;
  final double progresso;

  EnvioAnexo copie({double? progresso}) {
    return EnvioAnexo(
      id: id,
      nome: nome,
      ehImagem: ehImagem,
      progresso: progresso ?? this.progresso,
    );
  }
}

class ChatEstado {
  const ChatEstado({
    this.mensagens = const <Mensagem>[],
    this.envios = const <EnvioAnexo>[],
    this.carregando = true,
    this.carregandoAnteriores = false,
    this.temMais = true,
    this.conectado = true,
    this.erro,
  });

  final List<Mensagem> mensagens;
  final List<EnvioAnexo> envios;
  final bool carregando;
  final bool carregandoAnteriores;
  final bool temMais;
  final bool conectado;
  final String? erro;

  ChatEstado copie({
    List<Mensagem>? mensagens,
    List<EnvioAnexo>? envios,
    bool? carregando,
    bool? carregandoAnteriores,
    bool? temMais,
    bool? conectado,
    String? erro,
    bool limpeErro = false,
  }) {
    return ChatEstado(
      mensagens: mensagens ?? this.mensagens,
      envios: envios ?? this.envios,
      carregando: carregando ?? this.carregando,
      carregandoAnteriores: carregandoAnteriores ?? this.carregandoAnteriores,
      temMais: temMais ?? this.temMais,
      conectado: conectado ?? this.conectado,
      erro: limpeErro ? null : (erro ?? this.erro),
    );
  }
}
