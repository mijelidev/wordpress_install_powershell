function DownloadWordPress {
    if (-not (Test-Path "wp-includes/version.php")) {
        wp core download | Out-Null
        Check-LastExitCode "Stahování WordPressu selhalo."
        Write-Host "✅ WordPress stažen."
    }
    else { Write-Host "✅ WordPress již stažen." }
}

function ConfigureWP {
    if (-not (Test-Path "wp-config.php")) {
        # Přesměrování výstupu do Out-Null, aby se nevypisovala návratová hodnota
        wp config create --dbname=$PROJECT_NAME --dbuser=$DB_USER --dbpass=$DB_PASS | Out-Null
        Check-LastExitCode "Vytvoření wp-config.php selhalo."
        Write-Host "✅ Konfigurační soubor wp-config.php vytvořen."
    }
}

function InstallWordPress {
    wp core install --url=$SITE_URL --title="$SITE_TITLE" --admin_user=$ADMIN_USER --admin_password="$ADMIN_PASS" --admin_email=$ADMIN_EMAIL | Out-Null
    Check-LastExitCode "Instalace WordPressu selhala."
    Write-Host "🎉 WordPress nainstalován."

    # Pokud je povoleno Multisite, proveď konverzi
    if ($MULTISITE) {
        Write-Host "🚀 Provádí se konverze na Multisite (režim: $($MULTISITE_MODE))..."
        $multisiteCommand = "wp core multisite-convert"
        if ($MULTISITE_MODE -eq 'subdomain') {
            $multisiteCommand += " --subdomains"
        }
        Invoke-Expression $multisiteCommand | Out-Null
        Check-LastExitCode "Konverze na WordPress Multisite selhala."
        Write-Host "✅ WordPress Multisite úspěšně aktivován."
    }
}

function SetTimezoneAndLanguage {
    wp language core install $WP_LOCALE | Out-Null
    wp site switch-language $WP_LOCALE | Out-Null
    Write-Host "✅ Lokalizace '$WP_LOCALE' stažena a aktivována."

    wp option update timezone_string $WP_TIMEZONE | Out-Null
    Write-Host "✅ Časové pásmo nastaveno na '$WP_TIMEZONE'."
}