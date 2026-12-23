namespace Chat.API.Dominio.Dtos.Respostas;

public record class AnexoResposta : IResposta
{
    public Guid Id { get; set; }
    public string NomeArquivo { get; set; } = string.Empty;
    public string TipoArquivo { get; set; } = string.Empty;
    public long TamanhoBytes { get; set; }
    public string Url { get; set; } = string.Empty;

    public static string CrieUrl(Guid conversaId, Guid anexoId) => $"/conversas/{conversaId}/anexos/{anexoId}";
}
