using Chat.API.Dominio.Dtos.Requisicoes;
using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Entidades;
using Chat.API.Dominio.Enumeradores;
using Chat.API.Dominio.Repositorios;
using Dapper;
using Npgsql;

namespace Chat.API.Infraestrutura.Repositorios;

public class RepositorioMensagens(NpgsqlDataSource fonte) : IRepositorioMensagens
{
    private const string SqlSelecao =
        """
        SELECT m.id, m.conversa_id, m.remetente_id, u.nome_exibicao AS nome_remetente,
               m.tipo::int AS tipo, m.conteudo, m.criada_em,
               a.id AS anexo_id, a.nome_arquivo, a.tipo_arquivo, a.tamanho_bytes
        FROM mensagens m
        JOIN usuarios u ON u.id = m.remetente_id
        LEFT JOIN LATERAL (
            SELECT id, nome_arquivo, tipo_arquivo, tamanho_bytes
            FROM anexos_mensagem
            WHERE mensagem_id = m.id
            LIMIT 1
        ) a ON TRUE
        """;

    public async Task<MensagemResposta> Crie(Guid conversaId, Guid remetenteId, string conteudo)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        Guid mensagemId = await conexao.ExecuteScalarAsync<Guid>(
            """
            INSERT INTO mensagens (conversa_id, remetente_id, tipo, conteudo)
            VALUES (@conversaId, @remetenteId, 0, @conteudo)
            RETURNING id
            """,
            new { conversaId, remetenteId, conteudo });

        return await ObtenhaMensagem(conexao, mensagemId, null);
    }

    public async Task<MensagemResposta> CrieComAnexo(NovoAnexo anexo)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();
        await using NpgsqlTransaction transacao = await conexao.BeginTransactionAsync();

        Guid mensagemId = await conexao.ExecuteScalarAsync<Guid>(
            """
            INSERT INTO mensagens (conversa_id, remetente_id, tipo, conteudo)
            VALUES (@ConversaId, @RemetenteId, @Tipo, @Legenda)
            RETURNING id
            """,
            new { anexo.ConversaId, anexo.RemetenteId, Tipo = (short)anexo.Tipo, anexo.Legenda },
            transacao);

        await conexao.ExecuteAsync(
            """
            INSERT INTO anexos_mensagem (mensagem_id, nome_arquivo, tipo_arquivo, tamanho_bytes, url_arquivo)
            VALUES (@mensagemId, @NomeArquivo, @TipoArquivo, @TamanhoBytes, @Chave)
            """,
            new { mensagemId, anexo.NomeArquivo, anexo.TipoArquivo, anexo.TamanhoBytes, anexo.Chave },
            transacao);

        MensagemResposta mensagem = await ObtenhaMensagem(conexao, mensagemId, transacao);
        await transacao.CommitAsync();

        return mensagem;
    }

    public async Task<IReadOnlyList<MensagemResposta>> Liste(Guid conversaId, DateTimeOffset? antes, int limite)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        IEnumerable<LinhaMensagem> linhas = await conexao.QueryAsync<LinhaMensagem>(
            SqlSelecao +
            """

            WHERE m.conversa_id = @conversaId
              AND m.excluida = FALSE
              AND (@antes::timestamptz IS NULL OR m.criada_em < @antes)
            ORDER BY m.criada_em DESC
            LIMIT @limite
            """,
            new { conversaId, antes = antes?.ToUniversalTime(), limite });

        return linhas.Reverse().Select(Converta).ToList();
    }

    public async Task<Anexo?> ObtenhaAnexo(Guid conversaId, Guid anexoId)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        return await conexao.QuerySingleOrDefaultAsync<Anexo>(
            """
            SELECT a.id, a.mensagem_id, a.nome_arquivo, a.tipo_arquivo, a.tamanho_bytes, a.url_arquivo
            FROM anexos_mensagem a
            JOIN mensagens m ON m.id = a.mensagem_id
            WHERE a.id = @anexoId AND m.conversa_id = @conversaId AND m.excluida = FALSE
            """,
            new { conversaId, anexoId });
    }

    private static async Task<MensagemResposta> ObtenhaMensagem(NpgsqlConnection conexao, Guid mensagemId, NpgsqlTransaction? transacao)
    {
        LinhaMensagem linha = await conexao.QuerySingleAsync<LinhaMensagem>(
            SqlSelecao + "\nWHERE m.id = @mensagemId",
            new { mensagemId },
            transacao);

        return Converta(linha);
    }

    private static MensagemResposta Converta(LinhaMensagem linha) => new()
    {
        Id = linha.Id,
        ConversaId = linha.ConversaId,
        RemetenteId = linha.RemetenteId,
        NomeRemetente = linha.NomeRemetente,
        Tipo = (TipoMensagem)linha.Tipo,
        Conteudo = linha.Conteudo ?? string.Empty,
        CriadaEm = linha.CriadaEm,
        Anexo = linha.AnexoId is null ? null : new AnexoResposta
        {
            Id = linha.AnexoId.Value,
            NomeArquivo = linha.NomeArquivo ?? string.Empty,
            TipoArquivo = linha.TipoArquivo ?? string.Empty,
            TamanhoBytes = linha.TamanhoBytes ?? 0,
            Url = AnexoResposta.CrieUrl(linha.ConversaId, linha.AnexoId.Value)
        }
    };

    private sealed class LinhaMensagem
    {
        public Guid Id { get; set; }
        public Guid ConversaId { get; set; }
        public Guid RemetenteId { get; set; }
        public string NomeRemetente { get; set; } = string.Empty;
        public int Tipo { get; set; }
        public string? Conteudo { get; set; }
        public DateTime CriadaEm { get; set; }
        public Guid? AnexoId { get; set; }
        public string? NomeArquivo { get; set; }
        public string? TipoArquivo { get; set; }
        public long? TamanhoBytes { get; set; }
    }
}
