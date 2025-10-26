function CheckOrCreateDatabase {
    param(
        [string]$ProjectName,
        [switch]$Yes
    )

    # Pokus o připojení k databázi, abychom zjistili, zda existuje.
    # Chyby přesměrujeme do $null, protože očekáváme, že může selhat.
    wp db query "SELECT 1;" 2>$null

    # Zkontrolujeme návratový kód posledního příkazu.
    # 0 znamená úspěch (databáze existuje), cokoliv jiného znamená chybu.
    if ($LASTEXITCODE -eq 0) {
        $dbExists = $true
    } else {
        $dbExists = $false
    }

    if ($dbExists) {
        if (-not $Yes) {
            $choice = Read-Host "⚠️ Databáze '$ProjectName' již existuje. Chcete ji smazat a vytvořit znovu? (Y/N)"
        }
        if ($Yes -or $choice -match '^[Yy]$') {
            Write-Host "⚙️ Probíhá mazání a nové vytváření databáze..."
            wp db drop --yes | Out-Null
            Check-LastExitCode "Smazání databáze selhalo."
            Write-Host "✅ Databáze byla odstraněna."
            wp db create | Out-Null
            Check-LastExitCode "Vytvoření databáze selhalo."
            Write-Host "✅ Databáze byla vytvořena."
        } else {
            Write-Host "Operace byla zrušena. Databáze '$ProjectName' zůstala nedotčena." -ForegroundColor Red
        }
    }
    else {
        wp db create | Out-Null
        Check-LastExitCode "Vytvoření databáze selhalo."
        Write-Host "✅ Databáze byla vytvořena."
    }
}
