using Chat.API.Dominio.Servicos;
using System.Security.Cryptography;
using System.Text;

namespace Chat.API.Infraestrutura.Servicos;

public class ServicoSenha : IServicoSenha
{
    private const int TamanhoSalt = 32;
    private const string Versao = "v1";

    private static readonly string HashFalso =
        $"{Versao}.{Convert.ToBase64String(new byte[TamanhoSalt])}.{Convert.ToBase64String(new byte[64])}";

    public string Gere(string senha)
    {
        byte[] salt = RandomNumberGenerator.GetBytes(TamanhoSalt);
        byte[] hash = Calcule(senha, salt);

        return $"{Versao}.{Convert.ToBase64String(salt)}.{Convert.ToBase64String(hash)}";
    }

    public bool Verifique(string senha, string? hash)
    {
        string[] partes = (hash ?? HashFalso).Split('.');

        if (partes.Length != 3 || partes[0] != Versao)
            return false;

        try
        {
            byte[] salt = Convert.FromBase64String(partes[1]);
            byte[] esperado = Convert.FromBase64String(partes[2]);
            byte[] calculado = Calcule(senha, salt);

            bool iguais = CryptographicOperations.FixedTimeEquals(calculado, esperado);

            return hash is not null && iguais;
        }
        catch (FormatException)
        {
            return false;
        }
    }

    private static byte[] Calcule(string senha, byte[] salt) =>
        HMACSHA512.HashData(salt, Encoding.UTF8.GetBytes(senha));
}
