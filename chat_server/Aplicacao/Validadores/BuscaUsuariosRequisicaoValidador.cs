using Chat.API.Dominio.Dtos.Requisicoes;
using FluentValidation;

namespace Chat.API.Aplicacao.Validadores;

public class BuscaUsuariosRequisicaoValidador : AbstractValidator<BuscaUsuariosRequisicao>
{
    public BuscaUsuariosRequisicaoValidador()
    {
        RuleFor(x => x.Termo)
            .NotEmpty().WithMessage("Informe o termo da busca.")
            .MinimumLength(2).WithMessage("O termo da busca deve ter no mínimo 2 caracteres.")
            .MaximumLength(50).WithMessage("O termo da busca deve ter no máximo 50 caracteres.");

        RuleFor(x => x.Limite)
            .InclusiveBetween(1, 50).WithMessage("O limite deve estar entre 1 e 50.");
    }
}
