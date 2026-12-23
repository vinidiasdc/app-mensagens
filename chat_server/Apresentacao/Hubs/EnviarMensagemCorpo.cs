namespace Chat.API.Apresentacao.Hubs;

public record EnviarMensagemCorpo(Guid ConversaId, string Texto);
