namespace Chat.API.Dominio.Excecoes;

public class ExcecaoProibido(string mensagem) : ExcecaoAplicacao(mensagem, 403);
