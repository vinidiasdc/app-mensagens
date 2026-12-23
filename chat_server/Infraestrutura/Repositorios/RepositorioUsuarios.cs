using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Entidades;
using Chat.API.Dominio.Excecoes;
using Chat.API.Dominio.Repositorios;
using Dapper;
using Npgsql;

namespace Chat.API.Infraestrutura.Repositorios;

public class RepositorioUsuarios(NpgsqlDataSource fonte) : IRepositorioUsuarios
{
    private const string Colunas = "id, nome_usuario, email, nome_exibicao, senha_hash, google_id";

    public async Task<Usuario?> ObtenhaPorEmail(string email)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        return await conexao.QuerySingleOrDefaultAsync<Usuario>(
            $"SELECT {Colunas} FROM usuarios WHERE email = @email", new { email });
    }

    public async Task<Usuario?> ObtenhaPorId(Guid id)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        return await conexao.QuerySingleOrDefaultAsync<Usuario>(
            $"SELECT {Colunas} FROM usuarios WHERE id = @id", new { id });
    }

    public async Task<Usuario?> ObtenhaPorGoogleId(string googleId)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        return await conexao.QuerySingleOrDefaultAsync<Usuario>(
            $"SELECT {Colunas} FROM usuarios WHERE google_id = @googleId", new { googleId });
    }

    public async Task<bool> ExisteNomeUsuario(string nomeUsuario)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        return await conexao.ExecuteScalarAsync<bool>(
            "SELECT EXISTS (SELECT 1 FROM usuarios WHERE nome_usuario = @nomeUsuario)", new { nomeUsuario });
    }

    public async Task<bool> ExisteEmail(string email)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        return await conexao.ExecuteScalarAsync<bool>(
            "SELECT EXISTS (SELECT 1 FROM usuarios WHERE email = @email)", new { email });
    }

    public async Task Crie(Usuario usuario)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        try
        {
            await conexao.ExecuteAsync(
                """
                INSERT INTO usuarios (id, nome_usuario, email, nome_exibicao, senha_hash, google_id)
                VALUES (@Id, @NomeUsuario, @Email, @NomeExibicao, @SenhaHash, @GoogleId)
                """,
                usuario);
        }
        catch (PostgresException ex) when (ex.SqlState == PostgresErrorCodes.UniqueViolation)
        {
            throw new ExcecaoDeConflito("Nome de usuário ou e-mail já cadastrado.");
        }
    }

    public async Task VinculeGoogle(Guid usuarioId, string googleId)
    {
        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        await conexao.ExecuteAsync(
            "UPDATE usuarios SET google_id = @googleId WHERE id = @usuarioId", new { usuarioId, googleId });
    }

    public async Task<IReadOnlyList<UsuarioResposta>> Busque(string termo, Guid exceto, int limite)
    {
        string padrao = "%" + termo.Replace("\\", "\\\\").Replace("%", "\\%").Replace("_", "\\_") + "%";

        await using NpgsqlConnection conexao = await fonte.OpenConnectionAsync();

        IEnumerable<UsuarioResposta> usuarios = await conexao.QueryAsync<UsuarioResposta>(
            """
            SELECT id, nome_usuario, nome_exibicao
            FROM usuarios
            WHERE id <> @exceto
              AND (nome_usuario ILIKE @padrao OR nome_exibicao ILIKE @padrao)
            ORDER BY nome_usuario
            LIMIT @limite
            """,
            new { exceto, padrao, limite });

        return usuarios.ToList();
    }
}
