using Chat.API.Dominio.Dtos.Requisicoes;
using FluentValidation;

namespace Chat.API.Aplicacao.Validadores;

public class AlteraMembroRequisicaoValidador : AbstractValidator<AlteraMembroRequisicao>
{
    public AlteraMembroRequisicaoValidador()
    {
        RuleFor(x => x.ConversaId).NotEmpty().WithMessage("A conversa é obrigatória.");
        RuleFor(x => x.MembroId).NotEmpty().WithMessage("O membro é obrigatório.");
    }
}
