#Requires -Version 5.1
# Парсинг routing-ai.txt (ссылка throne://route/...) для тестов и документации.

function ConvertFrom-ThroneRouteBase64Url {
    param([Parameter(Mandatory)][string]$Payload)
    $padded = $Payload.Replace('-', '+').Replace('_', '/')
    switch ($padded.Length % 4) {
        2 { $padded += '==' }
        3 { $padded += '=' }
    }
    $json = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($padded))
    return $json | ConvertFrom-Json
}

function Get-ThroneRouteDeepLinkFromFile {
    param([Parameter(Mandatory)][string]$TxtPath)
    if (-not (Test-Path -LiteralPath $TxtPath)) {
        throw "Не найден файл: $TxtPath"
    }
    foreach ($line in Get-Content -LiteralPath $TxtPath -Encoding UTF8) {
        $trimmed = $line.Trim()
        if ($trimmed -match '^throne://route/(.+)$') {
            return $trimmed
        }
    }
    throw "В $TxtPath нет строки throne://route/..."
}

function Get-ThroneRouteProfileFromFile {
    param([Parameter(Mandatory)][string]$TxtPath)
    $link = Get-ThroneRouteDeepLinkFromFile -TxtPath $TxtPath
    if ($link -notmatch '^throne://route/(.+)$') {
        throw 'Некорректная ссылка Throne route.'
    }
    return ConvertFrom-ThroneRouteBase64Url -Payload $Matches[1]
}