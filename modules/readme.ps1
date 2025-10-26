function CreateReadme {
    param(
        [string]$ProjectPath
    )

    $readmePath = Join-Path -Path $ProjectPath -ChildPath "readme.md"
    $projectName = (Get-Item -Path $ProjectPath).Name
    $projectName = (Get-Culture).TextInfo.ToTitleCase($projectName)
    $readmeContent = "# $($projectName) - WordPress projekt"

    try {
        $readmeContent | Out-File -FilePath $readmePath -Encoding utf8 -Force
        Write-Host "✅ Soubor readme.md byl úspěšně vytvořen." -ForegroundColor Green
    }
    catch {
        Write-Error "❌ Nepodařilo se vytvořit soubor readme.md. Chyba: $_"
    }
}
