namespace Chat.API.Dominio.Opcoes;

public record OpcoesJwt(string Chave, string Emissor, string Publico, int ExpiracaoMinutos);
