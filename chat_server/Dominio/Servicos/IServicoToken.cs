using Chat.API.Dominio.Dtos.Respostas;
using Chat.API.Dominio.Entidades;

namespace Chat.API.Dominio.Servicos;

public interface IServicoToken
{
    TokenResposta Gere(Usuario usuario);
}
