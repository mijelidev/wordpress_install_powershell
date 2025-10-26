# WordPress aThemes - Automatická instalace

[English version](README.md)

Tento projekt obsahuje sadu PowerShell skriptů pro plně automatizovanou instalaci a konfiguraci nové instance WordPressu. Skripty využívají [WP-CLI](https://wp-cli.org/) pro všechny operace s WordPressem.

## Předpoklady

Před spuštěním instalace se ujistěte, že máte nainstalované a dostupné v systémové cestě (PATH) následující nástroje:

- [PowerShell](https://docs.microsoft.com/en-us/powershell/scripting/install/installing-powershell)
- [WP-CLI](https://wp-cli.org/#installing)
- [MySQL](https://dev.mysql.com/downloads/mysql/) nebo [MariaDB](https://mariadb.org/download/)
- Webový server (např. [Apache](https://httpd.apache.org/download.cgi) nebo [Nginx](https://nginx.org/en/download.html))
-   **Záznam v `hosts` souboru**: Pro správnou funkci lokální URL adresy (např. `http://nazev-projektu.test`) je nutné přidat záznam do systémového souboru `hosts`.
    -   **Cesta k souboru ve Windows**: `C:\Windows\System32\drivers\etc\hosts`
        ```
        127.0.0.1 nazev-projektu.test
        ```
    - Nahraďte `nazev-projektu.test` vaší skutečnou adresou z konfiguračního souboru.

## Konfigurace

Veškerá konfigurace instalace se nachází v souboru `modules/project_config.ps1`.

Pro začátek zkopírujte soubor `modules/project_config.ps1.example` a přejmenujte ho na `project_config.ps1`. Poté si tento nový soubor otevřete a upravte podle svých potřeb. V ukázkovém souboru jsou u každé proměnné komentáře, které vysvětlují její účel.

```powershell
# modules/project_config.ps1

$PROJECT_NAME = "nazev-projektu"       # Název projektu, použije se pro název adresáře a databáze.
$SITE_TITLE = "Název webu"             # Titulek webu, který se zobrazí v záhlaví prohlížeče.
$HOME_PAGE_TITLE = "Úvodní stránka"    # Název úvodní stránky, která se vytvoří po instalaci.
$SITE_URL = "http://$($PROJECT_NAME).test" # URL adresa webu. Pro lokální vývoj se často používá koncovka .test.
$DB_USER = "root"                      # Uživatel pro připojení k databázi.
$DB_PASS = ""                          # Heslo pro připojení k databázi.

# Jazyk a časová zóna
$WP_LOCALE = "cs_CZ"                   # Jazyk WordPressu (např. "en_US", "cs_CZ").
$WP_TIMEZONE = "Europe/Prague"         # Časová zóna (např. "UTC+0", "Europe/Prague").

# Nastavení chování WordPressu
$AUTOSAVE_INTERVAL = 86400             # Interval automatického ukládání v sekundách (86400 = 24 hodin, pro deaktivaci).

# Multisite
$MULTISITE = $false                    # Nastavte na $true pro aktivaci WordPress Multisite.
$MULTISITE_MODE = "subdirectory"       # Režim Multisite: "subdomain" nebo "subdirectory".
```

## Použití

1.  **Připravte si adresář**: Skript vytvoří nový adresář pro váš projekt na stejné úrovni, jako je složka `wp_init`. Pokud adresář se stejným názvem již existuje, skript se vás zeptá na povolení ho smazat.
2.  **Naklonujte si repozitář** nebo si stáhněte soubory projektu.
3.  **Vytvořte a upravte konfigurační soubor**: Zkopírujte `modules/project_config.ps1.example` do `modules/project_config.ps1` a upravte hodnoty.
4.  **Spusťte hlavní instalační skript** z kořenového adresáře projektu pomocí PowerShellu:

    ```powershell
    .\install.ps1
    ```

    Alternativně můžete název projektu zadat přímo pomocí parametru `-ProjectName`. Tím přepíšete hodnoty `$PROJECT_NAME` a `$SITE_TITLE` nastavené v souboru `modules/project_config.ps1`. URL adresa (`$SITE_URL`) se také automaticky aktualizuje.

    ```powershell
    .\install.ps1 -ProjectName "muj-novy-projekt"
    ```

    Pro plně automatickou instalaci bez jakýchkoliv dotazů (například pro smazání existujícího adresáře nebo databáze) můžete použít parametr `-yes`.

    ```powershell
    .\install.ps1 -ProjectName "muj-novy-projekt" -yes
    ```

4.  Skript provede všechny kroky automaticky. Po dokončení instalace se v konzoli zobrazí přístupové údaje k nově vytvořené WordPress stránce.

## Popis skriptů

Projekt je rozdělen do několika modulárních skriptů pro lepší přehlednost a údržbu.

-   **`install.ps1`**: Hlavní skript, který spouští celý proces instalace. Načítá konfiguraci, moduly a volá jednotlivé funkce ve správném pořadí.

### Moduly (`modules/`)

-   **`admin.ps1`**: Generuje bezpečné, náhodné uživatelské jméno a heslo pro administrátora. Uživatelské jméno a e-mail jsou sjednocené (např. `admin_AbCdEf` a `admin_AbCdEf@example.com`). Po dokončení instalace se údaje zobrazí v konzoli.
-   **`content.ps1`**: Čistí výchozí obsah WordPressu (maže "Hello World" příspěvek, ukázkovou stránku, komentáře a pluginy Akismet a Hello Dolly). Zeptá se také, zda chcete nainstalovat plugin `create-block-theme`. Vytváří novou úvodní stránku.
-   **`database.ps1`**: Vytváří novou databázi. Pokud databáze se stejným názvem již existuje, zeptá se uživatele, zda si ji přeje smazat a vytvořit znovu.
-   **`functions.ps1`**: Obsahuje pomocné funkce používané napříč ostatními skripty (např. kontrola existence příkazů, zpracování chyb).
-   **`gitignore.ps1`**: Kopíruje předpřipravený soubor `wordpress.gitignore` do kořenového adresáře nového projektu jako `.gitignore`.
-   **`htaccess.ps1`**: Vytváří univerzální soubor `.htaccess`, který obsahuje bezpečnostní hlavičky, pravidla pro cachování a je kompatibilní jak se single-site, tak s multisite (subdoménovou i podadresářovou) instalací WordPressu.
-   **`readme.ps1`**: Vytvoří v kořenovém adresáři projektu soubor `readme.md` a vloží do něj nadpis H1 s názvem projektu.
-   **`project_config.ps1`**: Centrální konfigurační soubor.
-   **`permalinks.ps1`**: Nastavuje strukturu trvalých odkazů na `/%postname%/`, deaktivuje revize příspěvků a nastavuje interval automatického ukládání dle konfigurace.
-   **`tests.ps1`**: Po dokončení instalace spouští sadu jednoduchých testů, které ověřují, že vše proběhlo v pořádku (např. existence admina, správné nastavení úvodní stránky).
-   **`wordpress.ps1`**: Zajišťuje stažení a instalaci samotného jádra WordPressu (včetně případné konverze na Multisite), vytvoření `wp-config.php` a nastavení časové zóny a jazyka dle konfigurace.

## Logování

Průběh každé instalace se kompletně zaznamenává do logovacího souboru. Tento soubor naleznete v podsložce s názvem `.wp_init_[náhodný_sufix]` uvnitř nově vytvořeného adresáře s projektem (např. `muj-projekt/.wp_init_a1b2c3d4/install_log_ddMMyy-HHmmss.log`).

**Upozornění:** V logu jsou zaznamenány i vygenerované přihlašovací údaje k administraci WordPressu.

## Licence

Tento projekt je licencován pod licencí MIT.

**MIT Licence**

Copyright (c) 2025 mijeli_dev

Tímto se bezplatně uděluje oprávnění jakékoli osobě, která získá kopii tohoto softwaru a souvisejících dokumentačních souborů (dále jen „Software“), nakládat se Softwarem bez omezení, včetně, bez omezení, práv na používání, kopírování, úpravu, slučování, publikování, distribuci, sublicencování a/nebo prodej kopií Softwaru a umožnit osobám, kterým je Software poskytován, aby tak činily, za následujících podmínek:

Výše uvedené oznámení o autorských právech a toto oznámení o oprávnění musí být zahrnuto ve všech kopiích nebo podstatných částech Softwaru.

SOFTWARE JE POSKYTOVÁN „TAK, JAK JE“, BEZ ZÁRUKY JAKÉHOKOLI DRUHU, VÝSLOVNÉ NEBO PŘEDPOKLÁDANÉ, VČETNĚ, ALE NE OMEZENĚ, ZÁRUK PRODEJNOSTI, VHODNOSTI PRO URČITÝ ÚČEL A NEPORUŠENÍ PRÁV. V ŽÁDNÉM PŘÍPADĚ NEBUDOU AUTOŘI NEBO DRŽITELÉ AUTORSKÝCH PRÁV ODPOVĚDNÍ ZA JAKÉKOLI NÁROKY, ŠKODY NEBO JINOU ODPOVĚDNOST, AŤ UŽ PŘI PLNĚNÍ SMLOUVY, OBČANSKOPRÁVNÍM DELIKTU NEBO JINAK, VYPLÝVAJÍCÍ Z, Z NEBO V SOUVISLOSTI SE SOFTWAREM NEBO POUŽÍVÁNÍM NEBO JINÝM NAKLÁDÁNÍM SE SOFTWAREM.
