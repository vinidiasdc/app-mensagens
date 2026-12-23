using Chat.API.Dominio.Dtos.Requisicoes;
using FluentValidation;

namespace Chat.API.Aplicacao.Validadores;

public class CadastroUsuarioRequisicaoValidador : AbstractValidator<CadastroUsuarioRequisicao>
{
    public CadastroUsuarioRequisicaoValidador()
    {
        RuleFor(x => x.NomeUsuario)
            .NotEmpty().WithMessage("O nome de usuário é obrigatório.")
            .Length(3, 50).WithMessage("O nome de usuário deve ter entre 3 e 50 caracteres.")
            .Matches("^[A-Za-z0-9_.]+$").WithMessage("O nome de usuário só pode ter letras, números, ponto e sublinhado.");

        RuleFor(x => x.Email)
            .NotEmpty().WithMessage("O e-mail é obrigatório.")
            .MaximumLength(254).WithMessage("O e-mail deve ter no máximo 254 caracteres.")
            .EmailAddress().WithMessage("O e-mail informado é inválido.");

        RuleFor(x => x.Senha)
            .NotEmpty().WithMessage("A senha é obrigatória.")
            .MinimumLength(6).WithMessage("A senha deve ter no mínimo 6 caracteres.")
            .MaximumLength(100).WithMessage("A senha deve ter no máximo 100 caracteres.");
    }
}
