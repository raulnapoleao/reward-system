# Script para fazer push do Daily Reward System para GitHub
# Execute: .\push-to-github.ps1

$gitPath = "C:\Program Files\Git\bin\git.exe"

if (-not (Test-Path $gitPath)) {
    Write-Host "Git não encontrado em $gitPath"
    Write-Host "Tentando usar 'git' do PATH..."
    $gitPath = "git"
}

Write-Host "Inicializando repositório Git..."
& $gitPath init

Write-Host "Adicionando remote origin..."
& $gitPath remote add origin https://github.com/raulnapoleao/reward-system.git

Write-Host "Adicionando arquivos..."
& $gitPath add .

Write-Host "Fazendo commit..."
& $gitPath commit -m "Initial commit: Daily Reward System implementation"

Write-Host "Definindo branch main..."
& $gitPath branch -M main

Write-Host "Fazendo push para GitHub..."
& $gitPath push -u origin main

Write-Host "Concluído!"
