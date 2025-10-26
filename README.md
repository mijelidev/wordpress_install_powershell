# WordPress aThemes - Automatic Installation

[Česká verze](README_CZ.md)

This project contains a set of PowerShell scripts for fully automated installation and configuration of a new WordPress instance. The scripts use [WP-CLI](https://wp-cli.org/) for all WordPress operations.

## Prerequisites

Before running the installation, ensure you have the following tools installed and available in your system's PATH:

- [PowerShell](https://docs.microsoft.com/en-us/powershell/scripting/install/installing-powershell)
- [WP-CLI](https://wp-cli.org/#installing)
- [MySQL](https://dev.mysql.com/downloads/mysql/) or [MariaDB](https://mariadb.org/download/)
- A web server (e.g., [Apache](https://httpd.apache.org/download.cgi) or [Nginx](https://nginx.org/en/download.html))
-   **Entry in `hosts` file**: For the local URL (e.g., `http://project-name.test`) to work correctly, you must add an entry to your system's `hosts` file.
    -   **File path in Windows**: `C:\Windows\System32\drivers\etc\hosts`
        ```
        127.0.0.1 project-name.test
        ```
    - Replace `project-name.test` with the actual URL from your configuration file.

## Configuration

All installation settings are located in the `modules/project_config.ps1` file.

To start, copy the `modules/project_config.ps1.example` file and rename it to `project_config.ps1`. Then, open this new file and modify it to suit your needs. The example file includes comments for each variable explaining its purpose.

```powershell
# modules/project_config.ps1

$PROJECT_NAME = "project-name"         # Project name, used for the directory and database name.
$SITE_TITLE = "Site Title"               # Site title, displayed in the browser's header.
$HOME_PAGE_TITLE = "Home Page"      # Title of the home page created after installation.
$SITE_URL = "http://$($PROJECT_NAME).test"   # Site URL. The .test TLD is often used for local development.
$DB_USER = "root"                        # Database user.
$DB_PASS = ""                            # Database password.

# Language and Timezone
$WP_LOCALE = "en_US"                     # WordPress language (e.g., "en_US", "cs_CZ").
$WP_TIMEZONE = "UTC+0"                   # Timezone (e.g., "UTC+0", "Europe/Prague").

# WordPress Behavior Settings
$AUTOSAVE_INTERVAL = 86400               # Autosave interval in seconds (86400 = 24 hours, effectively disabling it).

# Multisite
$MULTISITE = $false                      # Set to $true to activate WordPress Multisite.
$MULTISITE_MODE = "subdirectory"         # Multisite mode: "subdomain" or "subdirectory".
```

## Usage

1.  **Prepare the directory**: The script will create a new directory for your project at the same level as the `wp_init` folder. If a directory with the same name already exists, the script will ask for permission to delete it.
2.  **Clone the repository** or download the project files.
3.  **Create and edit the configuration file**: Copy `modules/project_config.ps1.example` to `modules/project_config.ps1` and adjust the values.
4.  **Run the main installation script** from the project's root directory using PowerShell:

    ```powershell
    .\install.ps1
    ```

    Alternatively, you can specify the project name directly using the `-ProjectName` parameter. This will override the `$PROJECT_NAME` and `$SITE_TITLE` values set in `modules/project_config.ps1`. The site URL (`$SITE_URL`) will also be updated automatically.

    ```powershell
    .\install.ps1 -ProjectName "my-new-project"
    ```

    For a fully automated installation without any prompts (e.g., to delete an existing directory or database), you can use the `-yes` parameter.

    ```powershell
    .\install.ps1 -ProjectName "my-new-project" -yes
    ```

4.  The script will perform all steps automatically. After completion, the access credentials for the newly created WordPress site will be displayed in the console.

## Script Descriptions

The project is divided into several modular scripts for better clarity and maintenance.

-   **`install.ps1`**: The main script that runs the entire installation process. It loads the configuration, modules, and calls the individual functions in the correct order.

### Modules (`modules/`)

-   **`admin.ps1`**: Generates a secure, random username and password for the administrator. The username and email are unified (e.g., `admin_AbCdEf` and `admin_AbCdEf@example.com`). The credentials are displayed in the console upon completion.
-   **`content.ps1`**: Cleans up the default WordPress content (deletes the "Hello World" post, sample page, comments, and the Akismet and Hello Dolly plugins). It will also ask if you want to install the `create-block-theme` plugin. Creates a new home page.
-   **`database.ps1`**: Creates a new database. If a database with the same name already exists, it asks the user if they want to delete it and create it again.
-   **`functions.ps1`**: Contains helper functions used across other scripts (e.g., checking for command existence, error handling).
-   **`gitignore.ps1`**: Copies a pre-configured `wordpress.gitignore` file to the new project's root directory as `.gitignore`.
-   **`htaccess.ps1`**: Creates a universal `.htaccess` file that includes security headers, caching rules, and is compatible with both single-site and multisite (subdomain and subdirectory) WordPress installations.
-   **`readme.ps1`**: Creates a `readme.md` file in the project's root directory and inserts a H1 heading with the project name.
-   **`project_config.ps1`**: The central configuration file.
-   **`permalinks.ps1`**: Sets the permalink structure to `/%postname%/`, disables post revisions, and sets the auto-save interval according to the configuration.
-   **`tests.ps1`**: After installation, it runs a set of simple tests to verify that everything went well (e.g., admin existence, correct home page setup).
-   **`wordpress.ps1`**: Handles downloading and installing the WordPress core (including conversion to Multisite if enabled), creating `wp-config.php`, and setting the timezone and language based on the configuration.

## Logging

The progress of each installation is fully recorded in a log file. This file can be found in a subfolder named `.wp_init_[random_suffix]` within the newly created project directory (e.g., `my-project/.wp_init_a1b2c3d4/install_log_ddMMyy-HHmmss.log`).

**Warning:** The generated login credentials for the WordPress admin are also recorded in the log.

## License

This project is licensed under the MIT License.

**MIT License**

Copyright (c) 2025 mijeli_dev

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.