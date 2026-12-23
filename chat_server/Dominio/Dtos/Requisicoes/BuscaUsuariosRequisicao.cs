namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class BuscaUsuariosRequisicao(Guid UsuarioId, string Termo, int Limite) : IRequisicao;
