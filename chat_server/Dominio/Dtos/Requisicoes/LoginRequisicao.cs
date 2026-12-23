namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class LoginRequisicao(string Email, string Senha) : IRequisicao;
