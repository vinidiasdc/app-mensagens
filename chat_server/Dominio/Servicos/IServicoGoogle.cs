namespace Chat.API.Dominio.Servicos;

public record IdentidadeGoogle(string Id, string Email, string Nome, bool EmailVerificado);

public interface IServicoGoogle
{
    Task<IdentidadeGoogle> Valide(string idToken);
}
