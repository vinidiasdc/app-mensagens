namespace Chat.API.Dominio.Entidades;

public class Anexo
{
    public Guid Id { get; set; }
    public Guid MensagemId { get; set; }
    public string NomeArquivo { get; set; } = string.Empty;
    public string TipoArquivo { get; set; } = string.Empty;
    public long TamanhoBytes { get; set; }
    public string UrlArquivo { get; set; } = string.Empty;
}
