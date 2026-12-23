using Chat.API.Dominio.Enumeradores;

namespace Chat.API.Dominio.Dtos.Respostas;

public record class ConversaResposta : IResposta
{
    public Guid Id { get; set; }
    public TipoConversa Tipo { get; set; }

    public string Nome { get; set; } = string.Empty;

    public Guid? InterlocutorId { get; set; }

    public Guid CriadoPor { get; set; }
    public MensagemResposta? UltimaMensagem { get; set; }
}
