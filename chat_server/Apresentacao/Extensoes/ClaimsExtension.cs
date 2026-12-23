using Chat.API.Dominio.Excecoes;
using System.Security.Claims;

namespace Chat.API.Apresentacao.Extensoes;

public static class ClaimsExtension
{
    public static Guid ObtenhaUsuarioId(this ClaimsPrincipal usuario)
    {
        string? valor = usuario.FindFirstValue(ClaimTypes.NameIdentifier);

        return Guid.TryParse(valor, out Guid id)
            ? id
            : throw new ExcecaoNaoAutorizado("Sessão inválida.");
    }
}
