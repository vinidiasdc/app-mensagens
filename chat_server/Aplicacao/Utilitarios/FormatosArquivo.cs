using Chat.API.Dominio.Constantes;
using System.Text.RegularExpressions;

namespace Chat.API.Aplicacao.Utilitarios;

public static partial class FormatosArquivo
{
    public const int TamanhoCabecalho = 12;

    private static readonly HashSet<string> TiposImagem = ["image/jpeg", "image/png", "image/gif", "image/webp"];

    public static string? ObtenhaTipoImagem(ReadOnlySpan<byte> cabecalho)
    {
        if (cabecalho.StartsWith((ReadOnlySpan<byte>)[0xFF, 0xD8, 0xFF]))
            return "image/jpeg";

        if (cabecalho.StartsWith((ReadOnlySpan<byte>)[0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]))
            return "image/png";

        if (cabecalho.StartsWith("GIF87a"u8) || cabecalho.StartsWith("GIF89a"u8))
            return "image/gif";

        if (cabecalho.Length >= 12 && cabecalho.StartsWith("RIFF"u8) && cabecalho[8..12].SequenceEqual("WEBP"u8))
            return "image/webp";

        return null;
    }

    public static bool EhTipoImagem(string tipoArquivo) => TiposImagem.Contains(tipoArquivo);

    public static string NormalizeNome(string nome)
    {
        string semCaminho = nome.Replace('\\', '/');
        semCaminho = semCaminho[(semCaminho.LastIndexOf('/') + 1)..];
        string limpo = new string(semCaminho.Where(c => !char.IsControl(c)).ToArray()).Trim();

        return limpo.Length == 0 ? "arquivo" : limpo;
    }

    public static string NormalizeTipo(string? tipo)
    {
        string valor = (tipo ?? string.Empty).Trim().ToLowerInvariant();

        return valor.Length <= LimitesAnexo.MaximoCaracteresTipo && ExpressaoTipo().IsMatch(valor)
            ? valor
            : LimitesAnexo.TipoPadrao;
    }

    [GeneratedRegex(@"^[a-z0-9][a-z0-9!#$&^_.+-]*/[a-z0-9][a-z0-9!#$&^_.+-]*$")]
    private static partial Regex ExpressaoTipo();
}
