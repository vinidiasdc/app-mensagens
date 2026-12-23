namespace Chat.API.Dominio.Dtos.Respostas;

public record TokenResposta(string Token, DateTime Expiracao, UsuarioResposta Usuario) : IResposta;
