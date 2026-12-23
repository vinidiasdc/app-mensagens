using Chat.API.Dominio.Constantes;
using Chat.API.Dominio.Dtos.Requisicoes;
using FluentValidation;

namespace Chat.API.Aplicacao.Validadores;

public class EnvieAnexoRequisicaoValidador : AbstractValidator<EnvieAnexoRequisicao>
{
    public EnvieAnexoRequisicaoValidador()
    {
        RuleFor(x => x.ConversaId).NotEmpty().WithMessage("A conversa é obrigatória.");

        RuleFor(x => x.NomeArquivo)
            .NotEmpty().WithMessage("O nome do arquivo é obrigatório.")
            .MaximumLength(LimitesAnexo.MaximoCaracteresNome)
            .WithMessage($"O nome do arquivo deve ter no máximo {LimitesAnexo.MaximoCaracteresNome} caracteres.");

        RuleFor(x => x.TamanhoBytes)
            .GreaterThan(0).WithMessage("O arquivo está vazio.")
            .LessThanOrEqualTo(LimitesAnexo.MaximoBytesArquivo)
            .WithMessage($"O arquivo deve ter no máximo {LimitesAnexo.MaximoBytesArquivo / 1024 / 1024} MB.");

        RuleFor(x => x.Legenda)
            .Must(legenda => legenda is null || legenda.Length <= LimitesMensagem.MaximoCaracteres)
            .WithMessage($"A legenda deve ter no máximo {LimitesMensagem.MaximoCaracteres} caracteres.");
    }
}
