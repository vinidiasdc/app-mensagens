using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Entidades;
using Chat.API.Dominio.Enumeradores;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using Dapper;
using Npgsql;

namespace Chat.API.Infraestrutura.Repositorios;

public class RepositorioConversas(NpgsqlDataSource fonte) : IRepositorioConversas
{
    private const string SqlResumo =
        """
        SELECT c.id,
               c.tipo::int AS tipo,
               CASE WHEN c.tipo = 0 THEN u.nome_exibicao ELSE c.nome END AS nome,
               CASE WHEN c.tipo = 0 THEN u.id END AS interlocutor_id,
               c.criado_por,
               m.id AS ultima_id,
               m.remetente_id AS ultima_remetente_id,
               ru.nome_exibicao AS ultima_nome_remetente,
               m.tipo::int AS ultima_tipo,
               m.conteudo AS ultima_conteudo,
               m.criada_em AS ultima_criada_em,
               a.id AS ultima_anexo_id,
               a.nome_arquivo AS ultima_nome_arquivo,
               a.tipo_arquivo AS ultima_tipo_arquivo,
               a.tamanho_bytes AS ultima_tamanho_bytes
        FROM conversas c
        JOIN membros_conversa meu
          ON meu.conversa_id = c.id AND meu.usuario_id = @usuarioId AND meu.saiu_em IS NULL
        LEFT JOIN membros_conversa outro
          ON c.tipo = 0 AND outro.conversa_id = c.id AND outro.usuario_id <> @usuarioId
        LEFT JOIN usuarios u ON u.id = outro.usuario_id
        LEFT JOIN LATERAL (
            SELECT id, remetente_id, tipo, conteudo, criada_em
            FROM mensagens
            WHERE conversa_id = c.id AND excluida = FALSE
            ORDER BY criada_em DESC
            LIMIT 1
        ) m ON TRUE
        LEFT JOIN LATERAL (
            SELECT id, nome_arquivo, tipo_arquivo, tamanho_bytes
            FROM anexos_mensagem
            WHERE mensagem_id = m.id
            LIMIT 1
        ) a ON TRUE
        LEFT JOIN usuarios ru ON ru.id = m.remetente_id
        WHERE (@conversaId::uuid IS NULL OR c.id = @conversaId)
        ORDER BY COALESCE(m.criada_em, c.criado_em) DESC
        """;

    public async Task<Guid> ObtenhaOuCriePrivada(Guid usuarioId, Guid destinatarioId)
    {
        string chave = ChavePrivada(usuarioId, destinatarioId);

        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();
        await using NpgsqlTransaction transacao = await conexao.BeginTransactionAsync();

        Guid? criada = await conexao.QuerySingleOrDefaultAsync<Guid?>(
            """
            INSERT INTO conversas (tipo, criado_por, chave_privada)
            VALUES (0, @usuarioId, @chave)
            ON CONFLICT (chave_privada) DO NOTHING
            RETURNING id
            """,
            new { usuarioId, chave },
            transacao);

        Guid conversaId;

        if (criada is Guid novoId)
        {
            conversaId = novoId;

            await conexao.ExecuteAsync(
                """
                INSERT INTO membros_conversa (conversa_id, usuario_id, funcao)
                VALUES (@conversaId, @usuarioId, 0), (@conversaId, @destinatarioId, 0)
                """,
                new { conversaId, usuarioId, destinatarioId },
                transacao);
        }
        else
        {
            conversaId = await conexao.QuerySingleAsync<Guid>(
                "SELECT id FROM conversas WHERE chave_privada = @chave", new { chave }, transacao);

            await conexao.ExecuteAsync(
                "UPDATE membros_conversa SET saiu_em = NULL WHERE conversa_id = @conversaId AND saiu_em IS NOT NULL",
                new { conversaId },
                transacao);
        }

        await transacao.CommitAsync();

        return conversaId;
    }

    public async Task<Guid> CrieGrupo(Guid criadorId, string nome, IReadOnlyCollection<Guid> participantes)
    {
        Guid conversaId = Guid.NewGuid();

        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();
        await using NpgsqlTransaction transacao = await conexao.BeginTransactionAsync();

        try
        {
            await conexao.ExecuteAsync(
                "INSERT INTO conversas (id, tipo, nome, criado_por) VALUES (@conversaId, 1, @nome, @criadorId)",
                new { conversaId, nome, criadorId },
                transacao);

            await conexao.ExecuteAsync(
                "INSERT INTO membros_conversa (conversa_id, usuario_id, funcao) VALUES (@conversaId, @criadorId, 1)",
                new { conversaId, criadorId },
                transacao);

            await conexao.ExecuteAsync(
                "INSERT INTO membros_conversa (conversa_id, usuario_id, funcao) VALUES (@conversaId, @usuarioId, 0)",
                participantes.Select(usuarioId => new { conversaId, usuarioId }).ToList(),
                transacao);

            await transacao.CommitAsync();
        }
        catch (PostgresException ex) when (ex.SqlState == PostgresErrorCodes.ForeignKeyViolation)
        {
            throw new ExcecaoDeNegocio("Um ou mais participantes não existem.");
        }

        return conversaId;
    }

    public async Task<Conversa?> Obtenha(Guid conversaId)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        return await conexao.QuerySingleOrDefaultAsync<Conversa>(
            "SELECT id, tipo::int AS tipo, nome, criado_por FROM conversas WHERE id = @conversaId",
            new { conversaId });
    }

    public async Task<IReadOnlyList<ConversaResposta>> ListeDoUsuario(Guid usuarioId)
    {
        return await ConsulteResumos(usuarioId, null);
    }

    public async Task<ConversaResposta?> ObtenhaResumo(Guid conversaId, Guid usuarioId)
    {
        IReadOnlyList<ConversaResposta> resumos = await ConsulteResumos(usuarioId, conversaId);

        return resumos.FirstOrDefault();
    }

    public async Task<bool> EhMembro(Guid conversaId, Guid usuarioId)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        return await conexao.ExecuteScalarAsync<bool>(
            """
            SELECT EXISTS (
                SELECT 1 FROM membros_conversa
                WHERE conversa_id = @conversaId AND usuario_id = @usuarioId AND saiu_em IS NULL
            )
            """,
            new { conversaId, usuarioId });
    }

    public async Task<IReadOnlyList<Guid>> ListeIdsMembros(Guid conversaId)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        IEnumerable<Guid> ids = await conexao.QueryAsync<Guid>(
            "SELECT usuario_id FROM membros_conversa WHERE conversa_id = @conversaId AND saiu_em IS NULL",
            new { conversaId });

        return ids.ToList();
    }

    public async Task<IReadOnlyList<MembroResposta>> ListeMembros(Guid conversaId)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        IEnumerable<MembroResposta> membros = await conexao.QueryAsync<MembroResposta>(
            """
            SELECT m.usuario_id, u.nome_usuario, u.nome_exibicao, m.funcao::int AS funcao
            FROM membros_conversa m
            JOIN usuarios u ON u.id = m.usuario_id
            WHERE m.conversa_id = @conversaId AND m.saiu_em IS NULL
            ORDER BY u.nome_exibicao
            """,
            new { conversaId });

        return membros.ToList();
    }

    public async Task AdicioneMembro(Guid conversaId, Guid usuarioId)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        await conexao.ExecuteAsync(
            """
            INSERT INTO membros_conversa (conversa_id, usuario_id, funcao)
            VALUES (@conversaId, @usuarioId, 0)
            ON CONFLICT (conversa_id, usuario_id) DO UPDATE SET saiu_em = NULL
            """,
            new { conversaId, usuarioId });
    }

    public async Task<bool> RemovaMembro(Guid conversaId, Guid usuarioId)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        int afetados = await conexao.ExecuteAsync(
            """
            UPDATE membros_conversa SET saiu_em = NOW()
            WHERE conversa_id = @conversaId AND usuario_id = @usuarioId AND saiu_em IS NULL
            """,
            new { conversaId, usuarioId });

        return afetados > 0;
    }

    private async Task<IReadOnlyList<ConversaResposta>> ConsulteResumos(Guid usuarioId, Guid? conversaId)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        IEnumerable<LinhaResumo> linhas = await conexao.QueryAsync<LinhaResumo>(
            SqlResumo, new { usuarioId, conversaId });

        return linhas.Select(l => new ConversaResposta
        {
            Id = l.Id,
            Tipo = (TipoConversa)l.Tipo,
            Nome = l.Nome ?? "Conversa",
            InterlocutorId = l.InterlocutorId,
            CriadoPor = l.CriadoPor,
            UltimaMensagem = l.UltimaId is null ? null : new MensagemResposta
            {
                Id = l.UltimaId.Value,
                ConversaId = l.Id,
                RemetenteId = l.UltimaRemetenteId ?? Guid.Empty,
                NomeRemetente = l.UltimaNomeRemetente ?? string.Empty,
                Tipo = (TipoMensagem)(l.UltimaTipo ?? 0),
                Conteudo = l.UltimaConteudo ?? string.Empty,
                CriadaEm = l.UltimaCriadaEm ?? default,
                Anexo = l.UltimaAnexoId is null ? null : new AnexoResposta
                {
                    Id = l.UltimaAnexoId.Value,
                    NomeArquivo = l.UltimaNomeArquivo ?? string.Empty,
                    TipoArquivo = l.UltimaTipoArquivo ?? string.Empty,
                    TamanhoBytes = l.UltimaTamanhoBytes ?? 0,
                    Url = AnexoResposta.CrieUrl(l.Id, l.UltimaAnexoId.Value)
                }
            }
        }).ToList();
    }

    private static string ChavePrivada(Guid a, Guid b) =>
        string.CompareOrdinal(a.ToString(), b.ToString()) <= 0 ? $"{a}:{b}" : $"{b}:{a}";

    private sealed class LinhaResumo
    {
        public Guid Id { get; set; }
        public int Tipo { get; set; }
        public string? Nome { get; set; }
        public Guid? InterlocutorId { get; set; }
        public Guid CriadoPor { get; set; }
        public Guid? UltimaId { get; set; }
        public Guid? UltimaRemetenteId { get; set; }
        public string? UltimaNomeRemetente { get; set; }
        public int? UltimaTipo { get; set; }
        public string? UltimaConteudo { get; set; }
        public DateTime? UltimaCriadaEm { get; set; }
        public Guid? UltimaAnexoId { get; set; }
        public string? UltimaNomeArquivo { get; set; }
        public string? UltimaTipoArquivo { get; set; }
        public long? UltimaTamanhoBytes { get; set; }
    }
}
