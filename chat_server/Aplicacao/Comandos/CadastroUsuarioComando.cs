using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Entidades;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using Chat.API.Dominio.Servicos;
using FluentValidation;

namespace Chat.API.Aplicacao.Comandos;

public class CadastroUsuarioComando(
    IValidator<CadastroUsuarioRequisicao> validator,
    IRepositorioUsuarios repositorio,
    IServicoSenha servicoSenha,
    IServicoToken servicoToken) : ComandoComRetornoAbstrato<CadastroUsuarioRequisicao, TokenResposta>(validator)
{
    protected override async Task<TokenResposta> Processe(CadastroUsuarioRequisicao requisicao)
    {
        string nomeUsuario = requisicao.NomeUsuario.Trim().ToLowerInvariant();
        string email = requisicao.Email.Trim().ToLowerInvariant();

        if (await repositorio.ExisteNomeUsuario(nomeUsuario))
            throw new ExcecaoDeConflito("Este nome de usuário já está em uso.");

        if (await repositorio.ExisteEmail(email))
            throw new ExcecaoDeConflito("Este e-mail já está cadastrado.");

        Usuario usuario = new()
        {
            Id = Guid.NewGuid(),
            NomeUsuario = nomeUsuario,
            Email = email,
            NomeExibicao = nomeUsuario,
            SenhaHash = servicoSenha.Gere(requisicao.Senha)
        };

        await repositorio.Crie(usuario);

        return servicoToken.Gere(usuario);
    }
}
