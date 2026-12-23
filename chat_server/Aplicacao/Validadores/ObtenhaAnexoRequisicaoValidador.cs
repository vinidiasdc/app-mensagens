using Chat.API.Dominio.Dtos.Requisicoes;
using FluentValidation;

namespace Chat.API.Aplicacao.Validadores;

public class ObtenhaAnexoRequisicaoValidador : AbstractValidator<ObtenhaAnexoRequisicao>
{
    public ObtenhaAnexoRequisicaoValidador()
    {
        RuleFor(x => x.ConversaId).NotEmpty().WithMessage("A conversa é obrigatória.");
        RuleFor(x => x.AnexoId).NotEmpty().WithMessage("O anexo é obrigatório.");
    }
}
