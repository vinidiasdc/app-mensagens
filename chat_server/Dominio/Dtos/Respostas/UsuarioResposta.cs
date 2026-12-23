namespace Chat.API.Dominio.Dtos.Respostas;

public record class UsuarioResposta : IResposta
{
    public Guid Id { get; set; }
    public string NomeUsuario { get; set; } = string.Empty;
    public string NomeExibicao { get; set; } = string.Empty;
}
