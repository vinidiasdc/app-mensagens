using Chat.API.Dominio.Dtos.Requisicoes;
using FluentValidation;

namespace Chat.API.Aplicacao.Validadores;

public class ListeMembrosRequisicaoValidador : AbstractValidator<ListeMembrosRequisicao>
{
    public ListeMembrosRequisicaoValidador()
    {
        RuleFor(x => x.ConversaId).NotEmpty().WithMessage("A conversa é obrigatória.");
    }
}
