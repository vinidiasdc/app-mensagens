namespace Chat.API.Dominio.Excecoes;

public class ExcecaoNaoEncontrado(string mensagem) : ExcecaoAplicacao(mensagem, 404);
