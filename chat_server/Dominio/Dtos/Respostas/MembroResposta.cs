using Chat.API.Dominio.Enumeradores;

namespace Chat.API.Dominio.Dtos.Respostas;

public record class MembroResposta : IResposta
{
    public Guid UsuarioId { get; set; }
    public string NomeUsuario { get; set; } = string.Empty;
    public string NomeExibicao { get; set; } = string.Empty;
    public FuncaoMembro Funcao { get; set; }
}
