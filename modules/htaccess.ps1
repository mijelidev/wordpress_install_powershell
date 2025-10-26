function CreateHtaccess {
    param(
        [string]$ProjectPath
    )

    $htaccessContent = @"
# ----------------------------------------------------------------------
# ZÁKLADNÍ BEZPEČNOST A KOMPATIBILITA
# ----------------------------------------------------------------------

# Zapni mod_rewrite (musí být aktivní na serveru)
<IfModule mod_rewrite.c>
RewriteEngine On
RewriteBase /

# Chraň systémové soubory
<FilesMatch "^(wp-config\.php|readme\.html|license\.txt|xmlrpc\.php)$">
    Order allow,deny
    Deny from all
</FilesMatch>

# Zakázat přímý přístup do adresářů
Options -Indexes

# Povolit přístup k existujícím souborům a složkám
RewriteCond %{REQUEST_FILENAME} -f [OR]
RewriteCond %{REQUEST_FILENAME} -d
RewriteRule ^ - [L]

# Přesměrovat všechny ostatní požadavky na index.php
RewriteRule ^index\.php$ - [L]
RewriteRule . index.php [L]
</IfModule>

# ----------------------------------------------------------------------
# MULTISITE PODPORA
# ----------------------------------------------------------------------
# Automaticky funguje i pro single site
# WP si interně určí, zda jde o multisite (subdir / subdomain)
# Není nutné měnit při přepnutí mezi single/multisite

# Přidat lomítko do /wp-admin
RewriteRule ^wp-admin$ wp-admin/ [R=301,L]

# ----------------------------------------------------------------------
# DOPORUČENÉ HLAVIČKY PRO BEZPEČNOST
# ----------------------------------------------------------------------
<IfModule mod_headers.c>
# Základní bezpečnostní hlavičky
Header set X-Frame-Options "SAMEORIGIN"
Header set X-Content-Type-Options "nosniff"
Header set Referrer-Policy "strict-origin-when-cross-origin"
Header set X-XSS-Protection "1; mode=block"
Header always set Strict-Transport-Security "max-age=31536000; includeSubDomains; preload"
</IfModule>

# ----------------------------------------------------------------------
# UPRAVY PRO CACHE (volitelné)
# ----------------------------------------------------------------------
<IfModule mod_expires.c>
    ExpiresActive On
    ExpiresByType image/jpg "access plus 1 year"
    ExpiresByType image/jpeg "access plus 1 year"
    ExpiresByType image/gif "access plus 1 year"
    ExpiresByType image/png "access plus 1 year"
    ExpiresByType text/css "access plus 1 month"
    ExpiresByType text/javascript "access plus 1 month"
    ExpiresByType application/javascript "access plus 1 month"
    ExpiresByType application/x-javascript "access plus 1 month"
</IfModule>

# ----------------------------------------------------------------------
# KONEC
# ----------------------------------------------------------------------
# Tento .htaccess funguje pro single site i multisite (subdir/subdomain)
# Stačí jej mít v kořenové složce instalace WordPressu
"@

    $htaccessPath = Join-Path -Path $ProjectPath -ChildPath ".htaccess"

    try {
        $htaccessContent | Out-File -FilePath $htaccessPath -Encoding utf8 -Force
        Write-Host "✅ Soubor .htaccess byl úspěšně vytvořen." -ForegroundColor Green
    }
    catch {
        Write-Error "❌ Nepodařilo se vytvořit soubor .htaccess. Chyba: $_"
    }
}