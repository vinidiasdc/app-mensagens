namespace Chat.API.Dominio.Constantes;

public static class LimitesAnexo
{
    public const long MaximoBytesImagem = 10L * 1024 * 1024;
    public const long MaximoBytesArquivo = 25L * 1024 * 1024;
    public const long MaximoBytesRequisicao = MaximoBytesArquivo + 1024 * 1024;
    public const int MaximoCaracteresNome = 255;
    public const int MaximoCaracteresTipo = 127;
    public const string TipoPadrao = "application/octet-stream";
}
