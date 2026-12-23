using Chat.API.Dominio.Repositorios;
using Chat.API.Dominio.Servicos;
using Chat.API.Infraestrutura.Servicos;
using Dapper;
using Microsoft.Extensions.DependencyInjection;
using Npgsql;
using System.Reflection;

namespace Chat.API.Infraestrutura.Extensoes;

public static class InfraestruturaExtension
{
    public static void AdicioneDependenciasInfraestrutura(this IServiceCollection serviceCollection, string connectionString)
    {
        DefaultTypeMap.MatchNamesWithUnderscores = true;

        serviceCollection.AddSingleton(NpgsqlDataSource.Create(connectionString));

        serviceCollection.AddSingleton<IServicoSenha, ServicoSenha>();
        serviceCollection.AddSingleton<IServicoToken, ServicoToken>();
        serviceCollection.AddSingleton<IServicoGoogle, ServicoGoogle>();
        serviceCollection.AddSingleton<IArmazenamentoArquivos, ArmazenamentoLocal>();

        AdicioneRepositorios(serviceCollection);
    }

    private static void AdicioneRepositorios(IServiceCollection serviceCollection)
    {
        IEnumerable<Type> classeRepositorios = Assembly.GetExecutingAssembly()
            .GetTypes()
            .Where(t => typeof(IRepositorio).IsAssignableFrom(t)
                && t.IsClass
                && !t.IsAbstract);

        foreach (Type repositorio in classeRepositorios)
        {
            Type? interfaceEspecifica = repositorio.GetInterfaces()
                .FirstOrDefault(i => i != typeof(IRepositorio) && typeof(IRepositorio).IsAssignableFrom(i));

            if (interfaceEspecifica is not null)
                serviceCollection.AddScoped(interfaceEspecifica, repositorio);
        }
    }
}
