function CleanContent {
    param(
        [switch]$Yes
    )
    $pluginsToDelete = @('hello', 'akismet')
    foreach ($plugin in $pluginsToDelete) {
        try { wp plugin delete $plugin | Out-Null; Write-Host "✅ Plugin '$plugin' odstraněn." } catch { Write-Host "⚠️ Plugin '$plugin' nenalezen, přeskočeno." }
    }

    # Dotaz na instalaci Create Block Theme
    if (-not $Yes) {
        $answer = Read-Host "❔ Chceš nainstalovat plugin 'Create Block Theme'? (y/n)"
    }
    if ($Yes -or $answer -eq "y" -or $answer -eq "Y") {
        Write-Host "⚙️ Stahuji plugin 'Create Block Theme'..."
        wp plugin install create-block-theme --activate --quiet | Out-Null
        Write-Host "✅ Plugin 'Create Block Theme' byl nainstalován a aktivován."
    }
    else {
        Write-Host "⏭️ Instalace pluginu 'Create Block Theme' přeskočena."
    }

    # Mazání výchozího obsahu
    $postIds = $(wp post list --post_type=post --format=ids)
    if ($postIds) {
        wp post delete $postIds --force | Out-Null
    }

    $pageIds = $(wp post list --post_type=page --format=ids)
    if ($pageIds) {
        wp post delete $pageIds --force | Out-Null
    }

    # Explicitní smazání 'Sample Page', pokud stále existuje
    try { wp post delete 2 --force | Out-Null } catch {}

    Write-Host "✅ Výchozí obsah (příspěvky a stránky) odstraněny."

    try {
        $commentIds = $(wp comment list --format=ids)
        if ($commentIds) {
            wp comment delete $commentIds --force | Out-Null
            Write-Host "✅ Komentáře odstraněny."
        }
    } catch {}
}

function CreateHomePage {
    param([string]$HomePageTitle)
    $ADMIN_ID = $(wp user get $ADMIN_USER --field=ID)
    $global:HOME_ID = $(wp post create --post_type=page --post_title=$HomePageTitle --post_status=publish --post_author=$ADMIN_ID --porcelain)
    wp option update show_on_front page | Out-Null
    wp option update page_on_front $global:HOME_ID | Out-Null
    Write-Host "✅ Vstupní stránka '$HomePageTitle' nastavena jako hlavní."
}
