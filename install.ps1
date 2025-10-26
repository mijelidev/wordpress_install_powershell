param(
    [string]$ProjectName,
    [switch]$Yes
)

[System.Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$ErrorActionPreference = 'Stop'

# ----------------------------
# Načtení konfiguračního souboru
# ----------------------------
$ConfigPath = ".\modules\project_config.ps1"
$ExampleConfigPath = ".\modules\project_config.ps1.example"

if (-not (Test-Path $ConfigPath)) {
    if (-not (Test-Path $ExampleConfigPath)) {
        Write-Host "❌  Kritická chyba: Chybí konfigurační soubor '$ConfigPath' i jeho šablona '$ExampleConfigPath'." -ForegroundColor Red
        exit 1
    }

    $choice = Read-Host "❔ Konfigurační soubor '$ConfigPath' nenalezen. Chcete ho vytvořit z šablony? (y/n)"
    if ($choice -eq 'y') {
        Copy-Item -Path $ExampleConfigPath -Destination $ConfigPath
        Write-Host "✅  Konfigurační soubor byl vytvořen. Prosím, upravte hodnoty v souboru '$ConfigPath' a spusťte skript znovu." -ForegroundColor Green
        exit 0
    } else {
        Write-Host "❌  Instalaci nelze spustit bez konfiguračního souboru." -ForegroundColor Red
        exit 1
    }
}

. $ConfigPath   # načtení proměnných

# Přepsání hodnot z příkazové řádky, pokud byly zadány
if (-not [string]::IsNullOrEmpty($ProjectName)) {
    $PROJECT_NAME = $ProjectName
    $SITE_URL = "http://$PROJECT_NAME.test"
    $SITE_TITLE = $ProjectName
    Write-Host "ℹ️  Hodnota 'PROJECT_NAME' byla přepsána na '$PROJECT_NAME' z příkazové řádky." -ForegroundColor Cyan
    Write-Host "ℹ️  Hodnota 'SITE_URL' byla automaticky aktualizována na '$SITE_URL'." -ForegroundColor Cyan
    Write-Host "ℹ️  Hodnota 'SITE_TITLE' byla automaticky aktualizována na '$SITE_TITLE'." -ForegroundColor Cyan
}

# ----------------------------
# Získání adresáře hlavního skriptu
# ----------------------------
$scriptDir = $PSScriptRoot

# ----------------------------
# Načtení modulů
# ----------------------------
$modulePath = ".\modules"
. "$modulePath\functions.ps1"
. "$modulePath\admin.ps1"
. "$modulePath\database.ps1"
. "$modulePath\wordpress.ps1"
. "$modulePath\content.ps1"
. "$modulePath\permalinks.ps1"
. "$modulePath\htaccess.ps1"
. "$modulePath\readme.ps1"
. "$modulePath\gitignore.ps1"
. "$modulePath\tests.ps1"

# ----------------------------
# Kontrola WP-CLI
# ----------------------------
Check-Command wp

try {
    # ----------------------------
    # Příprava cest a vytvoření adresáře
    # ----------------------------
    $parentDir = Split-Path -Parent $scriptDir
    $projectPath = Join-Path $parentDir $PROJECT_NAME
    CreateProjectFolder $parentDir $PROJECT_NAME -Yes:$Yes

    $randomSuffix = Get-RandomString -length 20
    $wpInitPath = Join-Path $projectPath ".wp_init_$randomSuffix"
    if (-not (Test-Path $wpInitPath)) {
        mkdir $wpInitPath | Out-Null
    }

    # ----------------------------
    # Logování instalace
    # ----------------------------
    $timestamp = Get-Date -Format "ddMMyy-HHmmss"
    $logFile = Join-Path $wpInitPath "install_log_${timestamp}.log"
    Start-Transcript -Path $logFile -Append
    Write-Host "✅ Byl vytvořen nový adresář projektu: $($projectPath)" -ForegroundColor Green


    # ----------------------------
    # Instalace WordPressu
    # ----------------------------
    Write-Host "⚙️ Generuji přihlašovací údaje..."
    GenerateAdminCredentials -ProjectName $PROJECT_NAME -WpInitPath $wpInitPath
    Write-Host "⚙️ Stahuji WordPress..."
    DownloadWordPress
    Write-Host "⚙️ Konfiguruji WordPress (wp-config.php)..."
    ConfigureWP
    Write-Host "⚙️ Kontroluji a vytvářím databázi..."
    CheckOrCreateDatabase $PROJECT_NAME -Yes:$Yes
    Write-Host "⚙️ Instaluji jádro WordPressu..."
    InstallWordPress
    Write-Host "⚙️ Nastavuji jazyk a časovou zónu..."
    SetTimezoneAndLanguage
    Write-Host "⚙️ Čistím výchozí obsah..."
    CleanContent -Yes:$Yes
    Write-Host "⚙️ Vytvářím úvodní stránku..."
    CreateHomePage $HOME_PAGE_TITLE
    Write-Host "⚙️ Nastavuji trvalé odkazy a revize..."
    SetupPermalinks
    Write-Host "⚙️ Vytvářím .htaccess..."
    CreateHtaccess -ProjectPath $projectPath
    Write-Host "⚙️ Vytvářím readme.md..."
    CreateReadme -ProjectPath $projectPath
    Write-Host "⚙️ Kopíruji .gitignore..."
    Copy-GitignoreToProject

    # ----------------------------
    # Vytvoření složky pro zálohy DB
    # ----------------------------
    Write-Host "⚙️ Vytvářím složku pro zálohy DB..."
    $dbBackupPath = Join-Path $projectPath ".db"
    if (-not (Test-Path $dbBackupPath)) {
        mkdir $dbBackupPath | Out-Null
    }
    Write-Host "✅ Složka pro zálohy '.db' byla vytvořena." -ForegroundColor Green

    # ----------------------------
    # Testy
    # ----------------------------
    Write-Host "--------------------------------------------------"
    RunPostInstallTests

    # ----------------------------
    # Výpis přístupových údajů
    # ----------------------------
    Write-Host "--------------------------------------------------"
    Write-Host "✅ Hotovo! WordPress byl úspěšně nainstalován." -ForegroundColor Green
    Write-Host "URL webu:      $SITE_URL"
    Write-Host "Admin URL:     $SITE_URL/wp-admin/"
    Write-Host "Uživatel:      $ADMIN_USER"
    Write-Host "Heslo:         $ADMIN_PASS" -ForegroundColor Yellow
    Write-Host "--------------------------------------------------"

} catch {
    Write-Host ""
    Write-Host "❌ PROCES INSTALACE SELHAL!" -ForegroundColor Red
    Write-Host "--------------------------------------------------"
    Write-Host "CHYBA: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host "Příkaz, který selhal: $($_.InvocationInfo.MyCommand)" -ForegroundColor Red
    Write-Host "Řádek: $($_.InvocationInfo.ScriptLineNumber), Skript: $($_.InvocationInfo.ScriptName)" -ForegroundColor Red
    Write-Host "--------------------------------------------------"
    Write-Host "ℹ️ Pro více detailů se podívejte do logovacího souboru, pokud byl vytvořen."

} finally {
    # Tento blok se provede vždy.
    # Stop-Transcript se volá bezpodmínečně s potlačením chyb,
    # aby se zajistilo uvolnění souboru, i když PowerShell
    # ukončí transkripci automaticky po chybě.
    Stop-Transcript -ErrorAction SilentlyContinue
}