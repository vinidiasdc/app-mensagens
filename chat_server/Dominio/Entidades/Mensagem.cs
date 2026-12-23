namespace Chat.API.Dominio.Entidades;

public class Mensagem
{
    public Guid Id { get; set; }
    public Guid ConversaId { get; set; }
    public Guid RemetenteId { get; set; }
    public string Conteudo { get; set; } = string.Empty;
    public DateTime CriadaEm { get; set; }
}
