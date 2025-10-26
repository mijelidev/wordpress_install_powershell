function Check-Command {
    param([string]$cmd)
    if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
        throw "$cmd není dostupný. Přidej ho do PATH."
    }
}

function Check-LastExitCode {
    param([string]$message)
    if ($LASTEXITCODE -ne 0) {
        Write-Host "❌ Chyba: $message" -ForegroundColor Red
        throw $message
    }
}

function Get-RandomString {
    param([int]$length = 12)
    $chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
    -join ((1..$length) | ForEach-Object { $chars[(Get-Random -Minimum 0 -Maximum $chars.Length)] })
}

function CreateProjectFolder {
    param(
        [string]$BasePath,
        [string]$ProjectName,
        [switch]$Yes
    )
    $projectPath = Join-Path $BasePath $ProjectName

    if (Test-Path $projectPath) {
        if (-not $Yes) {
            $choice = Read-Host "❔ Adresář '$projectPath' již existuje. Chcete ho smazat a vytvořit nový? (y/n)"
        }
        if ($Yes -or $choice -eq 'y') {
            Write-Host "⚙️ Mažu starý adresář..." -ForegroundColor Yellow
            $oldProgressPreference = $ProgressPreference
            $ProgressPreference = 'SilentlyContinue'
            Remove-Item -Path $projectPath -Recurse -Force *> $null
            $ProgressPreference = $oldProgressPreference
            Write-Host "✅ Starý adresář byl smazán." -ForegroundColor Green
        } else {
            Write-Host "❌ Operace přerušena uživatelem." -ForegroundColor Red
            exit 1
        }
    }

    Write-Host "⚙️  Vytvářím nový adresář projektu..."
    mkdir $projectPath | Out-Null
    Write-Host "✅ Nový adresář projektu byl úspěšně vytvořen." -ForegroundColor Green
    Set-Location $projectPath
}
