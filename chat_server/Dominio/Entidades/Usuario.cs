namespace Chat.API.Dominio.Entidades;

public class Usuario
{
    public Guid Id { get; set; }
    public string NomeUsuario { get; set; } = string.Empty;
    public string Email { get; set; } = string.Empty;
    public string NomeExibicao { get; set; } = string.Empty;
    public string? SenhaHash { get; set; }
    public string? GoogleId { get; set; }
}
