<#
    Script: Remover Apps pré-instalados (usuário atual + novos usuários)
    Observação: Este script pede elevação automática se necessário.
#>

# ============================
# AUTOELEVAÇÃO (se não for admin)
# ============================
if (-not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()
    ).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {

    Write-Host "⏫ Reabrindo PowerShell como Administrador..."
    Start-Process powershell -Verb RunAs -ArgumentList ('-ExecutionPolicy Bypass -File "' + $MyInvocation.MyCommand.Definition + '"')
    exit
}

# ============================
# LISTA DE PACOTES A REMOVER
# ============================
$Packages = @(
    # Jogos e entretenimento
    'Microsoft.MicrosoftSolitaireCollection', # Solitaire
    'Microsoft.BingNews',                     # Bing News
    'Microsoft.XboxGamingOverlay',            # Game Bar
    'Microsoft.GamingApp',                    # Xbox App
    'Microsoft.XboxApp',                      # Xbox antigo
    # Feedback e tutoriais
    'Microsoft.WindowsFeedbackHub',           # Hub de Comentários
    'Microsoft.GetStarted',                   # Introdução / Dicas
    'Microsoft.GetHelp',                      # Obter Ajuda
    # Produtividade e comunicação
    'Clipchamp.Clipchamp',                    # Microsoft Clipchamp
    'MicrosoftTeams', 'MSTeams',              # Microsoft Teams (novo e antigo)
    'Microsoft.Todos',                        # Microsoft To Do
    'OutlookForWindows',                      # Novo Outlook
    'microsoft.windowscommunicationsapps',    # Outlook antigo / Mail e Calendário
    # Apps adicionais incluídos pelo usuário
    'Microsoft.Linkedin',                     # LinkedIn
    'SpotifyAB.SpotifyMusic'                  # Spotify
)

# ============================
# FUNÇÕES AUXILIARES
# ============================
function Remove-FromCurrentUser {
    param([string]$Pattern)
    $pkgs = Get-AppxPackage -Name $Pattern -ErrorAction SilentlyContinue
    if ($pkgs) {
        $pkgs | ForEach-Object {
            try {
                Write-Host "🧹 Removendo do usuário atual: $($_.Name)"
                Remove-AppxPackage -Package $_.PackageFullName -ErrorAction Stop
            } catch {
                Write-Warning "⚠️ Falha ao remover $($_.Name): $($_.Exception.Message)"
            }
        }
    }
}

function Deprovision-NewUsers {
    param([string]$Pattern)
    $prov = Get-AppxProvisionedPackage -Online | Where-Object { $_.DisplayName -like $Pattern }
    if ($prov) {
        $prov | ForEach-Object {
            try {
                Write-Host "🚫 Desprovisionando (novos usuários): $($_.DisplayName)"
                Remove-AppxProvisionedPackage -Online -PackageName $_.PackageName -ErrorAction Stop | Out-Null
            } catch {
                Write-Warning "⚠️ Falha ao desprovisionar $($_.DisplayName): $($_.Exception.Message)"
            }
        }
    }
}

# ============================
# EXECUÇÃO
# ============================
foreach ($p in $Packages) {
    Remove-FromCurrentUser -Pattern $p
    Deprovision-NewUsers -Pattern $p
}

Write-Host "`n✅ Concluído!"
Write-Host "Reinicie o computador para remover atalhos restantes do menu Iniciar."
