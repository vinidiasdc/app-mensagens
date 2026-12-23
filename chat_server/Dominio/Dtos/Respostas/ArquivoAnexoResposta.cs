namespace Chat.API.Dominio.Dtos.Respostas;

public record class ArquivoAnexoResposta(Stream Conteudo, string NomeArquivo, string TipoArquivo, bool EhImagem) : IResposta;
