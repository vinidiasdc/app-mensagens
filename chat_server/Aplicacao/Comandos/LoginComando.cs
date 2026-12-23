using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Entidades;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using Chat.API.Dominio.Servicos;
using FluentValidation;

namespace Chat.API.Aplicacao.Comandos;

public class LoginComando(
    IValidator<LoginRequisicao> validator,
    IRepositorioUsuarios repositorio,
    IServicoSenha servicoSenha,
    IServicoToken servicoToken) : ComandoComRetornoAbstrato<LoginRequisicao, TokenResposta>(validator)
{
    protected override async Task<TokenResposta> Processe(LoginRequisicao requisicao)
    {
        Usuario? usuario = await repositorio.ObtenhaPorEmail(requisicao.Email.Trim().ToLowerInvariant());

        bool senhaValida = servicoSenha.Verifique(requisicao.Senha, usuario?.SenhaHash);

        if (usuario is null || !senhaValida)
            throw new ExcecaoNaoAutorizado("E-mail ou senha inválidos.");

        return servicoToken.Gere(usuario);
    }
}
