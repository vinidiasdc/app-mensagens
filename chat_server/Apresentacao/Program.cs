using Chat.API.Aplicacao.Extensoes;
using Chat.API.Apresentacao.Endpoints;
using Chat.API.Apresentacao.Hubs;
using Chat.API.Apresentacao.Middlewares;
using Chat.API.Apresentacao.Servicos;
using Chat.API.Dominio.Constantes;
using Chat.API.Dominio.Opcoes;
using Chat.API.Dominio.Servicos;
using Chat.API.Infraestrutura.Extensoes;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.Http.Features;
using Microsoft.Extensions.Primitives;
using Microsoft.IdentityModel.Tokens;
using Serilog;
using System.Text;

WebApplicationBuilder builder = WebApplication.CreateBuilder(args);

builder.Host.UseSerilog((context, config) =>
    config.ReadFrom.Configuration(context.Configuration));

string Obrigatorio(string chave) =>
    builder.Configuration[chave] is { Length: > 0 } valor
        ? valor
        : throw new InvalidOperationException(
            $"Configuração obrigatória ausente: '{chave}'. Defina a variável de ambiente '{chave.Replace(":", "__")}'.");

OpcoesJwt opcoesJwt = new(
    Chave: Obrigatorio("Jwt:Key"),
    Emissor: Obrigatorio("Jwt:Issuer"),
    Publico: Obrigatorio("Jwt:Audience"),
    ExpiracaoMinutos: int.TryParse(builder.Configuration["Jwt:ExpiracaoMinutos"], out int minutos) && minutos > 0 ? minutos : 60);

if (Encoding.UTF8.GetByteCount(opcoesJwt.Chave) < 32)
    throw new InvalidOperationException("A chave 'Jwt:Key' deve ter no mínimo 32 caracteres.");

string connectionString = Obrigatorio("ConnectionStrings:Postgres");

string[] origensPermitidas = builder.Configuration.GetSection("Cors:Origens").Get<string[]>() ?? [];

builder.Services.AddSingleton(opcoesJwt);
builder.Services.AddSingleton(new OpcoesGoogle(builder.Configuration["Google:ClientId"]));
builder.Services.AddSingleton(new OpcoesArmazenamento(
    builder.Configuration["Armazenamento:Diretorio"] is { Length: > 0 } diretorio
        ? diretorio
        : Path.Combine(builder.Environment.ContentRootPath, "arquivos")));

builder.WebHost.ConfigureKestrel(opcoes => opcoes.Limits.MaxRequestBodySize = LimitesAnexo.MaximoBytesRequisicao);
builder.Services.Configure<FormOptions>(opcoes => opcoes.MultipartBodyLengthLimit = LimitesAnexo.MaximoBytesRequisicao);

builder.Services
    .AddAuthentication(JwtBearerDefaults.AuthenticationScheme)
    .AddJwtBearer(options =>
    {
        options.TokenValidationParameters = new TokenValidationParameters
        {
            ValidateIssuerSigningKey = true,
            IssuerSigningKey = new SymmetricSecurityKey(Encoding.UTF8.GetBytes(opcoesJwt.Chave)),
            ValidateIssuer = true,
            ValidIssuer = opcoesJwt.Emissor,
            ValidateAudience = true,
            ValidAudience = opcoesJwt.Publico,
            ValidateLifetime = true,
            ClockSkew = TimeSpan.FromSeconds(30)
        };

        options.Events = new JwtBearerEvents
        {
            OnMessageReceived = context =>
            {
                StringValues accessToken = context.Request.Query["access_token"];

                if (!StringValues.IsNullOrEmpty(accessToken) && context.HttpContext.Request.Path.StartsWithSegments("/chat"))
                    context.Token = accessToken.ToString();

                return Task.CompletedTask;
            }
        };
    });

builder.Services.AddAuthorization();
builder.Services.Configure<RouteHandlerOptions>(opcoes => opcoes.ThrowOnBadRequest = true);

builder.Services.AddCors(opcoes => opcoes.AddDefaultPolicy(politica => politica
    .WithOrigins(origensPermitidas)
    .AllowAnyHeader()
    .AllowAnyMethod()
    .AllowCredentials()));

builder.Services.AddSignalR();
builder.Services.AddSingleton<INotificadorChat, NotificadorChat>();
builder.Services.AdicioneDependenciasAplicacao();
builder.Services.AdicioneDependenciasInfraestrutura(connectionString);

WebApplication app = builder.Build();

app.UseSerilogRequestLogging();
app.UseMiddleware<ExceptionMiddleware>();
app.UseCors();
app.UseAuthentication();
app.UseAuthorization();

app.MapGet("/saude", () => Results.Ok(new { status = "ok" }));

app.AdicioneEndpointsAutenticacao();
app.AdicioneEndpointsUsuarios();
app.AdicioneEndpointsConversas();

app.MapHub<ChatHub>("/chat");

app.Run();
