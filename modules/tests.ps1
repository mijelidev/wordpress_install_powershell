function RunPostInstallTests {
    Write-Host "🔎 Spouštím testy instalace..."
    $testsFailed = $false

    # Test přihlášení admina
    $adminExists = wp user get $ADMIN_USER --field=ID 2>$null
    if ($adminExists) {
        Write-Host "✅ Test přihlášení admina"
    }
    else {
        Write-Host "❌ Test přihlášení admina selhal"
        $testsFailed = $true
    }

    # Test permalink struktury
    $permalinkStructure = wp option get permalink_structure 2>$null
    if ($permalinkStructure -eq '/%postname%/') {
        Write-Host "✅ Test permalinks"
    }
    else {
        Write-Host "❌ Test permalinks selhalo"
        $testsFailed = $true
    }


    # Test existence front page
    $frontPage = wp post get $HOME_ID --field=post_title 2>$null
    if ($frontPage -eq $HOME_PAGE_TITLE) {
        Write-Host "✅ Test existence front page"
    }
    else {
        Write-Host "❌ Test existence front page selhalo"
        $testsFailed = $true
    }

    # Test front page nastavení
    $frontPageID = wp option get page_on_front 2>$null
    if ($frontPageID -eq $HOME_ID) {
        Write-Host "✅ Test front page nastavení"
    }
    else {
        Write-Host "❌ Test front page selhalo"
        $testsFailed = $true
    }

    # Test existence .gitignore
    $GitignorePath = Join-Path $projectPath ".gitignore"
    if (Test-Path $GitignorePath) {
        Write-Host "✅ Test existence .gitignore souboru"
    }
    else {
        Write-Host "❌ Test existence .gitignore souboru selhal. Soubor nebyl nalezen v $GitignorePath" -ForegroundColor Red
        $testsFailed = $true
    }

    # Výsledek
    if ($testsFailed) {
        Write-Host "❌ Některé testy selhaly. Zkontroluj log." -ForegroundColor Red
    }
    else {
        Write-Host "🎉 Všechny testy prošly." -ForegroundColor Green
    }
}