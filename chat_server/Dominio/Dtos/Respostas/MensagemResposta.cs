using Chat.API.Dominio.Enumeradores;

namespace Chat.API.Dominio.Dtos.Respostas;

public record class MensagemResposta : IResposta
{
    public Guid Id { get; set; }
    public Guid ConversaId { get; set; }
    public Guid RemetenteId { get; set; }
    public string NomeRemetente { get; set; } = string.Empty;
    public TipoMensagem Tipo { get; set; }
    public string Conteudo { get; set; } = string.Empty;
    public AnexoResposta? Anexo { get; set; }
    public DateTime CriadaEm { get; set; }
}
