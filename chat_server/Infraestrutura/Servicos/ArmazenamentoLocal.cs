using Chat.API.Dominio.Opcoes;
using Chat.API.Dominio.Servicos;

namespace Chat.API.Infraestrutura.Servicos;

public class ArmazenamentoLocal(OpcoesArmazenamento opcoes) : IArmazenamentoArquivos
{
    private readonly string _raiz = Path.GetFullPath(opcoes.Diretorio);

    public async Task<string> Salve(Stream conteudo)
    {
        DateTime agora = DateTime.UtcNow;
        string chave = $"{agora:yyyy}/{agora:MM}/{Guid.NewGuid():N}";
        string destino = ObtenhaCaminho(chave);
        string temporario = destino + ".tmp";

        Directory.CreateDirectory(Path.GetDirectoryName(destino)!);

        try
        {
            await using (FileStream arquivo = new(temporario, FileMode.CreateNew, FileAccess.Write, FileShare.None, 81920, true))
                await conteudo.CopyToAsync(arquivo);

            File.Move(temporario, destino);
        }
        catch
        {
            File.Delete(temporario);
            throw;
        }

        return chave;
    }

    public Stream? Abra(string chave)
    {
        string caminho = ObtenhaCaminho(chave);

        return File.Exists(caminho)
            ? new FileStream(caminho, FileMode.Open, FileAccess.Read, FileShare.Read, 81920, true)
            : null;
    }

    public void Remova(string chave)
    {
        File.Delete(ObtenhaCaminho(chave));
    }

    private string ObtenhaCaminho(string chave)
    {
        string caminho = Path.GetFullPath(Path.Combine(_raiz, chave));

        if (!caminho.StartsWith(_raiz + Path.DirectorySeparatorChar, StringComparison.Ordinal))
            throw new InvalidOperationException("Chave de arquivo inválida.");

        return caminho;
    }
}
