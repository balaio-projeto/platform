param(
    [Parameter(Mandatory = $true)][ValidateSet('sem-cache', 'com-cache')][string]$Modo,
    [string]$Base = 'http://host.docker.internal:8081',
    [string]$PastaScripts = $PSScriptRoot,
    [string]$Saida = (Join-Path $PSScriptRoot '..\..\docs\benchmark\cache')
)
$ErrorActionPreference = 'Stop'
New-Item -ItemType Directory -Force $Saida | Out-Null
$csv = Join-Path $Saida 'resultados-cache.csv'
if (-not (Test-Path $csv)) {
    'modo,vus,repeticao,duracao_s,requisicoes,vazao_por_s,p50_ms,p95_ms,p99_ms,falhas_taxa' | Set-Content -Encoding UTF8 $csv
}
$ci = [Globalization.CultureInfo]::InvariantCulture
foreach ($vus in 1, 10, 50) {
    docker run --rm -v "${PastaScripts}:/scripts" -v "${Saida}:/out" -e "BASE=$Base" -e "VUS=$vus" -e "DURACAO=10s" -e "REP=$Modo-aquecimento" grafana/k6:latest run --quiet /scripts/vitrine.js | Out-Null
    foreach ($rep in 1..5) {
        $nome = "$Modo-$rep"
        docker run --rm -v "${PastaScripts}:/scripts" -v "${Saida}:/out" -e "BASE=$Base" -e "VUS=$vus" -e "DURACAO=30s" -e "REP=$nome" grafana/k6:latest run --quiet /scripts/vitrine.js | Out-Null
        $r = Get-Content (Join-Path $Saida "vitrine-vus$vus-rep$nome.json") | ConvertFrom-Json
        $linha = '{0},{1},{2},30,{3},{4},{5},{6},{7},{8}' -f $Modo, $vus, $rep, $r.requisicoes,
            $r.vazao_por_s.ToString('F2', $ci), $r.p50_ms.ToString('F2', $ci), $r.p95_ms.ToString('F2', $ci),
            $r.p99_ms.ToString('F2', $ci), $r.falhas_taxa.ToString('F4', $ci)
        Add-Content -Encoding UTF8 $csv $linha
        Write-Output "modo=$Modo vus=$vus rep=$rep vazao=$([math]::Round($r.vazao_por_s,1))/s p95=$([math]::Round($r.p95_ms,1))ms falhas=$($r.falhas_taxa)"
    }
}
Write-Output "CONCLUIDO $Modo"
