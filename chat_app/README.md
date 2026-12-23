# chat_app

App de mensagens em tempo real (Flutter, Cubit, SignalR).

## Executar
```
flutter pub get
flutter run --dart-define-from-file=config.dev.json
```
No Android Studio: Run > Edit Configurations > Additional run args: `--dart-define-from-file=config.dev.json`

## config.dev.json
- `URL_BASE`: endereço da API (emulador Android: `http://10.0.2.2:5000`; celular na mesma rede: IP do computador)
- `GOOGLE_SERVER_CLIENT_ID`: ClientId do tipo Web do Google Cloud (login com Google).

## Estrutura
```
lib/
  main.dart, raiz_aplicativo.dart, aplicativo.dart   composição, providers e navegação raiz
  dependencias.dart                                  monta HTTP (Dio), SignalR e repositórios da API
  dominio/
    contratos/       RepositorioAutenticacao, RepositorioConversas, RepositorioAnexos, ServicoChat, ServicoArquivosLocais
    modelos/         Usuario, Sessao, Conversa, Mensagem, Anexo, ArquivoSelecionado, Membro
    enumeradores/    TipoConversa, TipoMensagem, OrigemAnexo, FuncaoMembro
    excecoes/        ExcecaoAplicacao
    constantes/      Limites (iguais aos validadores da API)
  infraestrutura/
    configuracao/    ConfiguracaoApp (--dart-define)
    repositorios/    implementações da API (Dio)
    servicos/        HTTP, SignalR, Google, armazenamento seguro e arquivos do aparelho (galeria, câmera, seletor, abrir)
  apresentacao/
    tema/            TemaApp (claro/escuro) e CoresChat
    cubits/          um Cubit + estado por funcionalidade
    telas/           carregando, login, cadastro, início (abas), conversas, busca, novo grupo, chat, prévia de anexo, imagem, membros, ajustes
    widgets/         componentes reaproveitáveis
    utilitarios/     datas, textos, validadores e avisos
```
A apresentação depende apenas dos contratos do domínio; a infraestrutura os implementa sobre a API REST e o hub `/chat`.

A API precisa estar no ar (veja `docker/up.ps1`). Para o celular alcançar o computador, use o IP da máquina na rede em `URL_BASE`.

## Testar com emuladores
O emulador enxerga o computador em `10.0.2.2`, então rode com:
```
flutter run --dart-define=URL_BASE=http://10.0.2.2:5000
```
Contas de teste criadas no banco local (senha `teste123`):
- `teste.alice` / `alice@teste.local`
- `teste.bruno` / `bruno@teste.local`
