using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Entidades;
using Chat.API.Dominio.Opcoes;
using Chat.API.Dominio.Servicos;
using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Text;

namespace Chat.API.Infraestrutura.Servicos;

public class ServicoToken(OpcoesJwt opcoes) : IServicoToken
{
    public TokenResposta Gere(Usuario usuario)
    {
        DateTime expiracao = DateTime.UtcNow.AddMinutes(opcoes.ExpiracaoMinutos);

        Claim[] claims =
        [
            new(ClaimTypes.NameIdentifier, usuario.Id.ToString()),
            new(ClaimTypes.Name, usuario.NomeUsuario),
            new(ClaimTypes.Email, usuario.Email)
        ];

        SymmetricSecurityKey chave = new(Encoding.UTF8.GetBytes(opcoes.Chave));
        SigningCredentials credenciais = new(chave, SecurityAlgorithms.HmacSha256);

        JwtSecurityToken token = new(
            issuer: opcoes.Emissor,
            audience: opcoes.Publico,
            claims: claims,
            expires: expiracao,
            signingCredentials: credenciais);

        return new TokenResposta(
            new JwtSecurityTokenHandler().WriteToken(token),
            expiracao,
            new UsuarioResposta
            {
                Id = usuario.Id,
                NomeUsuario = usuario.NomeUsuario,
                NomeExibicao = usuario.NomeExibicao
            });
    }
}
