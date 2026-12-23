namespace Chat.API.Dominio.Servicos;

public interface IServicoSenha
{
    string Gere(string senha);

    bool Verifique(string senha, string? hash);
}
