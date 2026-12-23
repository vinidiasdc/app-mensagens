using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Opcoes;
using Chat.API.Dominio.Servicos;
using Google.Apis.Auth;

namespace Chat.API.Infraestrutura.Servicos;

public class ServicoGoogle(OpcoesGoogle opcoes) : IServicoGoogle
{
    public async Task<IdentidadeGoogle> Valide(string idToken)
    {
        if (string.IsNullOrWhiteSpace(opcoes.ClientId))
            throw new ExcecaoDeNegocio("O login com Google não está configurado no servidor.");

        try
        {
            GoogleJsonWebSignature.ValidationSettings configuracao = new()
            {
                Audience = new[] { opcoes.ClientId }
            };

            GoogleJsonWebSignature.Payload payload = await GoogleJsonWebSignature.ValidateAsync(idToken, configuracao);

            return new IdentidadeGoogle(payload.Subject, payload.Email, payload.Name ?? payload.Email, payload.EmailVerified);
        }
        catch (InvalidJwtException)
        {
            throw new ExcecaoNaoAutorizado("Token do Google inválido ou expirado.");
        }
    }
}
