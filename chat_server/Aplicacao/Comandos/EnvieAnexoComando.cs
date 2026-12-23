using Chat.API.Aplicacao.Utilitarios;
using Chat.API.Dominio.Constantes;
using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Enumeradores;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using Chat.API.Dominio.Servicos;
using FluentValidation;

namespace Chat.API.Aplicacao.Comandos;

public class EnvieAnexoComando(
    IValidator<EnvieAnexoRequisicao> validator,
    IRepositorioConversas repositorioConversas,
    IRepositorioMensagens repositorioMensagens,
    IArmazenamentoArquivos armazenamento,
    INotificadorChat notificador) : ComandoComRetornoAbstrato<EnvieAnexoRequisicao, MensagemResposta>(validator)
{
    protected override async Task<MensagemResposta> Processe(EnvieAnexoRequisicao requisicao)
    {
        if (!await repositorioConversas.EhMembro(requisicao.ConversaId, requisicao.UsuarioId))
            throw new ExcecaoProibido("Você não participa desta conversa.");

        byte[] cabecalho = new byte[FormatosArquivo.TamanhoCabecalho];
        int lidos = await requisicao.Conteudo.ReadAtLeastAsync(cabecalho, cabecalho.Length, false);
        requisicao.Conteudo.Position = 0;

        string? tipoImagem = FormatosArquivo.ObtenhaTipoImagem(cabecalho.AsSpan(0, lidos));
        TipoMensagem tipo = tipoImagem is null ? TipoMensagem.Arquivo : TipoMensagem.Imagem;

        if (tipo == TipoMensagem.Imagem && requisicao.TamanhoBytes > LimitesAnexo.MaximoBytesImagem)
            throw new ExcecaoDeNegocio($"A imagem deve ter no máximo {LimitesAnexo.MaximoBytesImagem / 1024 / 1024} MB.");

        string? legenda = string.IsNullOrWhiteSpace(requisicao.Legenda) ? null : requisicao.Legenda.Trim();
        string chave = await armazenamento.Salve(requisicao.Conteudo);

        MensagemResposta mensagem;

        try
        {
            mensagem = await repositorioMensagens.CrieComAnexo(new NovoAnexo(
                requisicao.ConversaId,
                requisicao.UsuarioId,
                tipo,
                legenda,
                FormatosArquivo.NormalizeNome(requisicao.NomeArquivo),
                tipoImagem ?? FormatosArquivo.NormalizeTipo(requisicao.TipoArquivo),
                requisicao.TamanhoBytes,
                chave));
        }
        catch
        {
            armazenamento.Remova(chave);
            throw;
        }

        IReadOnlyList<Guid> destinatarios = await repositorioConversas.ListeIdsMembros(requisicao.ConversaId);
        await notificador.NotifiqueMensagem(destinatarios, mensagem);

        return mensagem;
    }
}
