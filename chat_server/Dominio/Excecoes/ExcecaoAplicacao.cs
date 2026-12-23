namespace Chat.API.Dominio.Excecoes;

public abstract class ExcecaoAplicacao(string mensagem, int statusCode) : Exception(mensagem)
{
    public int StatusCode { get; } = statusCode;
}
