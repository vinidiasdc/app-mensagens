using Chat.API.Dominio.Dtos.Requisicoes;
using FluentValidation;

namespace Chat.API.Aplicacao.Validadores;

public class ListeConversasRequisicaoValidador : AbstractValidator<ListeConversasRequisicao>
{
    public ListeConversasRequisicaoValidador()
    {
        RuleFor(x => x.UsuarioId).NotEmpty().WithMessage("O usuário é obrigatório.");
    }
}
