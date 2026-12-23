using Chat.API.Dominio.Dtos.Requisicoes;
using FluentValidation;

namespace Chat.API.Aplicacao.Validadores;

public class ListeMensagensRequisicaoValidador : AbstractValidator<ListeMensagensRequisicao>
{
    public ListeMensagensRequisicaoValidador()
    {
        RuleFor(x => x.ConversaId).NotEmpty().WithMessage("A conversa é obrigatória.");

        RuleFor(x => x.Limite)
            .InclusiveBetween(1, 100).WithMessage("O limite deve estar entre 1 e 100.");
    }
}
