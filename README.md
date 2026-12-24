Aplicativo de mensagens em tempo real com app mobile em **Flutter** e servidor em **ASP.NET Core (.NET 10)** com **SignalR**, **PostgreSQL** e **Docker**. Projeto de portfólio focado em APIs REST, WebSocket e arquitetura em camadas.

## Funcionalidades

- **Autenticação:** cadastro e login por e-mail e senha ou com conta Google, com sessão por JWT
- **Conversas privadas e grupos:** busca de usuários, criação de grupos e gestão de membros pelo criador
- **Mensagens em tempo real:** entrega via SignalR, histórico paginado e reconexão automática
- **Anexos:** envio de imagens da galeria ou da câmera e de arquivos, com prévia antes do envio
- **Organização:** filtros por todas, não lidas e grupos
- **Interface:** tema claro e escuro

## Capturas de tela

| Login | Conversas | Chat | Grupo |
| :---: | :---: | :---: | :---: |
| <img src="docs/prints/login.png" alt="Tela de login" width="200"> | <img src="docs/prints/conversas.png" alt="Lista de conversas" width="200"> | <img src="docs/prints/chat.png" alt="Conversa privada" width="200"> | <img src="docs/prints/grupo.png" alt="Conversa em grupo" width="200"> |

## Tecnologias

| Camada | Tecnologias |
| --- | --- |
| App mobile | Flutter, Cubit (`flutter_bloc`), Dio, SignalR client |
| Servidor | ASP.NET Core Minimal API, SignalR, JWT, FluentValidation, Serilog, Dapper |
| Banco de dados | PostgreSQL |
| Ambiente | Docker e Docker Compose |

## Arquitetura

Servidor e app seguem a mesma divisão em camadas: **Domínio**, **Aplicação**, **Infraestrutura** e **Apresentação**.

```
.
├── chat_app/        # App Flutter
├── chat_server/     # API ASP.NET Core com SignalR
├── docker/          # Compose, schema SQL e variáveis de ambiente
├── docs/            # Requisitos
└── prototipo/       # Protótipo das telas em HTML/CSS
```

## Segurança

- Senhas com hash HMAC-SHA512 e salt por usuário
- Configurações sensíveis lidas apenas de variáveis de ambiente
- Acesso às conversas restrito aos membros, com o remetente sempre vindo da sessão
- Validação de todas as requisições, CORS restrito e IDs públicos em GUID
