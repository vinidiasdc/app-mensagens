namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class LoginGoogleRequisicao(string IdToken) : IRequisicao;
