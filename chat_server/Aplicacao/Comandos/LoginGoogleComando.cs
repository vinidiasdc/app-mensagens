using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Entidades;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using Chat.API.Dominio.Servicos;
using FluentValidation;
using System.Text.RegularExpressions;

namespace Chat.API.Aplicacao.Comandos;

public partial class LoginGoogleComando(
    IValidator<LoginGoogleRequisicao> validator,
    IRepositorioUsuarios repositorio,
    IServicoGoogle servicoGoogle,
    IServicoToken servicoToken) : ComandoComRetornoAbstrato<LoginGoogleRequisicao, TokenResposta>(validator)
{
    protected override async Task<TokenResposta> Processe(LoginGoogleRequisicao requisicao)
    {
        IdentidadeGoogle identidade = await servicoGoogle.Valide(requisicao.IdToken);

        if (!identidade.EmailVerificado)
            throw new ExcecaoNaoAutorizado("O e-mail da conta Google não está verificado.");

        Usuario? usuario = await repositorio.ObtenhaPorGoogleId(identidade.Id);

        if (usuario is null)
        {
            string email = identidade.Email.Trim().ToLowerInvariant();
            usuario = await repositorio.ObtenhaPorEmail(email);

            if (usuario is not null)
            {
                await repositorio.VinculeGoogle(usuario.Id, identidade.Id);
                usuario.GoogleId = identidade.Id;
            }
            else
            {
                usuario = new Usuario
                {
                    Id = Guid.NewGuid(),
                    NomeUsuario = await GereNomeUsuario(email),
                    Email = email,
                    NomeExibicao = NomeExibicaoDe(identidade, email),
                    GoogleId = identidade.Id
                };

                await repositorio.Crie(usuario);
            }
        }

        return servicoToken.Gere(usuario);
    }

    private async Task<string> GereNomeUsuario(string email)
    {
        string baseNome = CaracteresInvalidos().Replace(email.Split('@')[0], string.Empty);

        if (baseNome.Length < 3)
            baseNome += "user";

        if (baseNome.Length > 40)
            baseNome = baseNome[..40];

        string candidato = baseNome;

        for (int tentativa = 0; tentativa < 10; tentativa++)
        {
            if (!await repositorio.ExisteNomeUsuario(candidato))
                return candidato;

            candidato = $"{baseNome}{Random.Shared.Next(1000, 10000)}";
        }

        throw new ExcecaoDeConflito("Não foi possível gerar um nome de usuário. Tente novamente.");
    }

    private static string NomeExibicaoDe(IdentidadeGoogle identidade, string email)
    {
        string nome = string.IsNullOrWhiteSpace(identidade.Nome) ? email.Split('@')[0] : identidade.Nome.Trim();
        return nome.Length > 100 ? nome[..100] : nome;
    }

    [GeneratedRegex("[^a-z0-9_.]")]
    private static partial Regex CaracteresInvalidos();
}
