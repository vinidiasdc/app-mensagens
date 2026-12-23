namespace Chat.API.Dominio.Excecoes;

public class ExcecaoDeNegocio(string mensagem) : ExcecaoAplicacao(mensagem, 400);
