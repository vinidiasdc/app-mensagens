using Chat.API.Dominio.Constantes;
using Chat.API.Dominio.Dtos.Requisicoes;
using FluentValidation;

namespace Chat.API.Aplicacao.Validadores;

public class EnviaMensagemRequisicaoValidador : AbstractValidator<EnviaMensagemRequisicao>
{
    public EnviaMensagemRequisicaoValidador()
    {
        RuleFor(x => x.ConversaId).NotEmpty().WithMessage("A conversa é obrigatória.");

        RuleFor(x => x.Texto)
            .Must(texto => !string.IsNullOrWhiteSpace(texto)).WithMessage("A mensagem não pode ser vazia.")
            .Must(texto => texto is null || texto.Length <= LimitesMensagem.MaximoCaracteres)
            .WithMessage($"A mensagem deve ter no máximo {LimitesMensagem.MaximoCaracteres} caracteres.");
    }
}
