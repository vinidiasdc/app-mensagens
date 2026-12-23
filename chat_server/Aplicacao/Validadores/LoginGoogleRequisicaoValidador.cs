using Chat.API.Dominio.Dtos.Requisicoes;
using FluentValidation;

namespace Chat.API.Aplicacao.Validadores;

public class LoginGoogleRequisicaoValidador : AbstractValidator<LoginGoogleRequisicao>
{
    public LoginGoogleRequisicaoValidador()
    {
        RuleFor(x => x.IdToken)
            .NotEmpty().WithMessage("O token do Google é obrigatório.");
    }
}
