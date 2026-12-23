namespace Chat.API.Dominio.Excecoes;

public class ExcecaoDeConflito(string mensagem) : ExcecaoAplicacao(mensagem, 409);
