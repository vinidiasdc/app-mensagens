namespace Chat.API.Dominio.Dtos.Requisicoes;

public record class CadastroUsuarioRequisicao(string NomeUsuario, string Email, string Senha) : IRequisicao;
