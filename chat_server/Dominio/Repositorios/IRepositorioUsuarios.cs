using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Entidades;

namespace Chat.API.Dominio.Repositorios;

public interface IRepositorioUsuarios : IRepositorio
{
    Task<Usuario?> ObtenhaPorEmail(string email);

    Task<Usuario?> ObtenhaPorId(Guid id);

    Task<Usuario?> ObtenhaPorGoogleId(string googleId);

    Task<bool> ExisteNomeUsuario(string nomeUsuario);

    Task<bool> ExisteEmail(string email);

    Task Crie(Usuario usuario);

    Task VinculeGoogle(Guid usuarioId, string googleId);

    Task<IReadOnlyList<UsuarioResposta>> Busque(string termo, Guid exceto, int limite);
}
