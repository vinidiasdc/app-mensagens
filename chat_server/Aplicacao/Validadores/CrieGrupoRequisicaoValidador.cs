using Chat.API.Dominio.Dtos.Requisicoes;
using FluentValidation;

namespace Chat.API.Aplicacao.Validadores;

public class CrieGrupoRequisicaoValidador : AbstractValidator<CrieGrupoRequisicao>
{
    public CrieGrupoRequisicaoValidador()
    {
        RuleFor(x => x.Nome)
            .NotEmpty().WithMessage("O nome do grupo é obrigatório.")
            .MaximumLength(100).WithMessage("O nome do grupo deve ter no máximo 100 caracteres.");

        RuleFor(x => x.Participantes)
            .NotNull().WithMessage("Informe os participantes do grupo.")
            .Must(p => p is { Count: >= 1 and <= 255 })
            .WithMessage("O grupo deve ter entre 1 e 255 participantes além de você.")
            .Must(p => p is null || p.All(id => id != Guid.Empty))
            .WithMessage("Há um participante inválido na lista.");
    }
}
