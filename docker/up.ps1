$ErrorActionPreference = 'Stop'

$arquivoEnv = Join-Path $PSScriptRoot '.env'
$arquivoCompose = Join-Path $PSScriptRoot 'compose.yml'
$containerBanco = 'db-app-mensagens'
$urlSaude = 'http://localhost:5000/saude'

function Obtenha-Variaveis {
    $variaveis = @{}

    foreach ($linha in Get-Content $arquivoEnv) {
        if ($linha -match '^\s*([A-Z0-9_]+)\s*=\s*(.*)$') {
            $variaveis[$Matches[1]] = $Matches[2].Trim()
        }
    }

    return $variaveis
}

function Verifique-Env {
    if (-not (Test-Path $arquivoEnv)) {
        throw 'Crie docker\.env a partir de docker\.env.example antes de subir o ambiente.'
    }

    $variaveis = Obtenha-Variaveis
    $obrigatorias = @('POSTGRES_PASSWORD', 'JWT_KEY')
    $ausentes = $obrigatorias | Where-Object { -not $variaveis[$_] }

    if ($ausentes) {
        throw "Preencha em docker\.env: $($ausentes -join ', ')."
    }
}

function Aguarde-Docker {
    docker info *> $null

    if ($LASTEXITCODE -eq 0) {
        return
    }

    $dockerDesktop = Join-Path $env:ProgramFiles 'Docker\Docker\Docker Desktop.exe'

    if (-not (Test-Path $dockerDesktop)) {
        throw 'Docker não está em execução e o Docker Desktop não foi encontrado.'
    }

    Write-Host 'Iniciando o Docker Desktop...'
    Start-Process $dockerDesktop

    for ($tentativa = 0; $tentativa -lt 60; $tentativa++) {
        Start-Sleep -Seconds 3
        docker info *> $null

        if ($LASTEXITCODE -eq 0) {
            return
        }
    }

    throw 'O Docker não respondeu a tempo.'
}

function Aguarde-Banco {
    for ($tentativa = 0; $tentativa -lt 40; $tentativa++) {
        $estado = docker inspect --format '{{.State.Health.Status}}' $containerBanco 2>$null

        if ($estado -eq 'healthy') {
            return
        }

        Start-Sleep -Seconds 2
    }

    throw 'O banco não ficou saudável a tempo. Veja: docker logs db-app-mensagens'
}

function Sincronize-Senha {
    $comando = 'echo "ALTER USER \"$POSTGRES_USER\" PASSWORD :''senha'';" | psql -q -v ON_ERROR_STOP=1 -v senha="$POSTGRES_PASSWORD" -U "$POSTGRES_USER" -d "$POSTGRES_DB"'
    docker exec $containerBanco sh -c $comando

    if ($LASTEXITCODE -ne 0) {
        throw 'Não foi possível aplicar a senha do .env no banco.'
    }
}

function Aguarde-Api {
    for ($tentativa = 0; $tentativa -lt 40; $tentativa++) {
        try {
            Invoke-RestMethod -Uri $urlSaude -TimeoutSec 3 | Out-Null
            return
        }
        catch {
            Start-Sleep -Seconds 2
        }
    }

    throw 'A API não respondeu a tempo. Veja: docker logs api-app-mensagens'
}

Verifique-Env
Aguarde-Docker

docker compose -f $arquivoCompose up -d --build

if ($LASTEXITCODE -ne 0) {
    throw 'Falha ao subir os contêineres.'
}

Aguarde-Banco
Sincronize-Senha
Aguarde-Api

Write-Host "Ambiente pronto. API em http://localhost:5000 (hub SignalR em /chat)."
