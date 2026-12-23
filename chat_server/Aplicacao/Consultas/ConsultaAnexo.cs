using Chat.API.Aplicacao.Utilitarios;
using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Entidades;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using Chat.API.Dominio.Servicos;
using FluentValidation;

namespace Chat.API.Aplicacao.Consultas;

public class ConsultaAnexo(
    IValidator<ObtenhaAnexoRequisicao> validator,
    IRepositorioConversas repositorioConversas,
    IRepositorioMensagens repositorioMensagens,
    IArmazenamentoArquivos armazenamento) : ConsultaAbstrato<ObtenhaAnexoRequisicao, ArquivoAnexoResposta>(validator)
{
    protected override async Task<ArquivoAnexoResposta?> Processe(ObtenhaAnexoRequisicao requisicao)
    {
        if (!await repositorioConversas.EhMembro(requisicao.ConversaId, requisicao.UsuarioId))
            throw new ExcecaoProibido("Você não participa desta conversa.");

        Anexo anexo = await repositorioMensagens.ObtenhaAnexo(requisicao.ConversaId, requisicao.AnexoId)
            ?? throw new ExcecaoNaoEncontrado("Anexo não encontrado.");

        Stream conteudo = armazenamento.Abra(anexo.UrlArquivo)
            ?? throw new ExcecaoNaoEncontrado("Arquivo não encontrado.");

        return new ArquivoAnexoResposta(
            conteudo, anexo.NomeArquivo, anexo.TipoArquivo, FormatosArquivo.EhTipoImagem(anexo.TipoArquivo));
    }
}
