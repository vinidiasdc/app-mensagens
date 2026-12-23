namespace Chat.API.Dominio.Servicos;

public interface IArmazenamentoArquivos
{
    Task<string> Salve(Stream conteudo);

    Stream? Abra(string chave);

    void Remova(string chave);
}
