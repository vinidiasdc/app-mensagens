using Chat.API.Dominio.Enumeradores;

namespace Chat.API.Dominio.Entidades;

public class Conversa
{
    public Guid Id { get; set; }
    public TipoConversa Tipo { get; set; }
    public string? Nome { get; set; }
    public Guid CriadoPor { get; set; }
}
