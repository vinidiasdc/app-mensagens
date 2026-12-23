namespace Chat.API.Dominio.Excecoes;

public class ExcecaoNaoAutorizado(string mensagem) : ExcecaoAplicacao(mensagem, 401);
