namespace Chat.API.Dominio.Excecoes;

public class ExcecaoTamanhoExcedido(string mensagem) : ExcecaoAplicacao(mensagem, 413);
