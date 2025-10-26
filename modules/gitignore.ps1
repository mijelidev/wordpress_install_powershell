# ------------------------------------------------------------------------------
# Copy project-specific .gitignore file
# ------------------------------------------------------------------------------

function Copy-GitignoreToProject {
    try {
        $SourceGitignore = Join-Path $PSScriptRoot "..\wordpress.gitignore"
        $DestinationGitignore = Join-Path $projectPath ".gitignore"

        if (-not (Test-Path $SourceGitignore)) {
            throw "Zdrojový soubor nebyl nalezen: $SourceGitignore"
        }

        Copy-Item -Path $SourceGitignore -Destination $DestinationGitignore -Force
        Write-Host "✅ Soubor .gitignore zkopírován."

    } catch {
        Write-Host "❌ Chyba při kopírování souboru .gitignore." -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor Red
        throw "Chyba při kopírování souboru .gitignore."
    }
}
