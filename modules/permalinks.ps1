function SetupPermalinks {
    wp option update permalink_structure '/%postname%/' | Out-Null
    wp rewrite flush --hard 2>$null | Out-Null
    Write-Host "✅ Permalinky nastaveny a pravidla aktualizována."

    wp config set WP_POST_REVISIONS false --raw | Out-Null
    Write-Host "✅ Revize příspěvků deaktivovány."

    wp config set AUTOSAVE_INTERVAL $AUTOSAVE_INTERVAL --raw | Out-Null
    Write-Host "✅ Interval automatického ukládání nastaven na $AUTOSAVE_INTERVAL sekund."
}
