using Chat.API.Dominio.Dtos.Requisicoes;
using FluentValidation;

namespace Chat.API.Aplicacao.Validadores;

public class AbraConversaPrivadaRequisicaoValidador : AbstractValidator<AbraConversaPrivadaRequisicao>
{
    public AbraConversaPrivadaRequisicaoValidador()
    {
        RuleFor(x => x.DestinatarioId)
            .NotEmpty().WithMessage("O destinatário é obrigatório.")
            .Must((requisicao, destinatarioId) => destinatarioId != requisicao.UsuarioId)
            .WithMessage("Não é possível abrir uma conversa consigo mesmo.");
    }
}
