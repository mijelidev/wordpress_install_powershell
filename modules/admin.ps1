# ----------------------------
# Funkce pro generování náhodného textu
# ----------------------------
function Get-RandomString {
    param([int]$length = 12)
    $chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789'
    -join ((1..$length) | ForEach-Object { $chars[(Get-Random -Minimum 0 -Maximum $chars.Length)] })
}

# ----------------------------
# Funkce pro generování admin credentials
# ----------------------------
function GenerateAdminCredentials {
    param(
        [string]$ProjectName,
        [string]$WpInitPath
    )

    $timestamp = Get-Date -Format "ddMMyy-HHmmss"

    $randomUserPart = Get-RandomString 6
    $global:ADMIN_USER = "admin_$($randomUserPart)"
    $global:ADMIN_PASS = Get-RandomString 16
    $global:ADMIN_EMAIL = "admin_$($randomUserPart)@example.com"

    Write-Host "✅ Přístupové údaje admina vygenerovány."
}
