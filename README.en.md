# wp-cli-utility

[日本語](README.md) | English

A collection of shell scripts that use WP-CLI to copy, set up, and check WordPress sites.

| Script | Purpose |
|---|---|
| [reprint-local.sh](reprint-local.sh) | Copy a live site to a [Local](https://localwp.com/) site |
| [reprint-local-pull.sh](reprint-local-pull.sh) | Copy the same site repeatedly with `reprint-local.sh` |
| [reprint-rs.sh](reprint-rs.sh) | Copy a live site to a site on shared hosting |
| [reprint-instawp.sh](reprint-instawp.sh) | Copy a live site to an InstaWP site |
| [get-remote-wp.sh](get-remote-wp.sh) | Restore an All-in-One WP Migration backup from a URL |
| [init.sh](init.sh) | Set up a new WordPress site for Japanese use |
| [check-wp.sh](check-wp.sh) | Show basic site information and find PHP files in the uploads folder |
| [change-admin_email-address.sh](change-admin_email-address.sh) | Change the administrator email address |
| [add_redirect_rules.sh](add_redirect_rules.sh) | Redirect images and other uploads to the production site |

All scripts except `add_redirect_rules.sh` require [WP-CLI](https://wp-cli.org/) (the `wp` command).

Most messages, including the `--help` text of the `reprint-*.sh` scripts, are in Japanese.

## Copying a site (reprint-*.sh)

These scripts use [reprint](https://github.com/WordPress/reprint) to download the files and database of the source site. They read the database credentials and site URL of the destination from its `wp-config.php` and database.

> [!WARNING]
> Tables in the destination database that have the same name as a source table are overwritten. The scripts do not back up the database, so save any data you want to keep first.

### Before you start

1. Install and activate the [Reprint Server plugin](https://wordpress.org/plugins/reprint/) on the source site.
2. Prepare an empty WordPress site as the destination.

`reprint.phar` is downloaded automatically on the first run.

### Running a copy

Run the script with `--dry-run` first to check the destination and what will be done. If everything looks right, run it again without `--dry-run`.

**To a Local site** (run on your Mac, with the site started in Local)

```bash
./reprint-local.sh mysite https://example.com --dry-run
```

`mysite` is the name of the site's folder inside `Local Sites`. This script also needs `local-wp`, a helper that runs commands inside a Local site, at `/usr/local/bin/local-wp`. It is not included in this repository. If yours is somewhere else, set its path in the `LOCAL_WP` environment variable.

**To a site on shared hosting** (connect over SSH and run in the WordPress folder)

```bash
curl -fsSL https://raw.githubusercontent.com/web-soudan/wp-cli-utility/main/reprint-rs.sh | bash -s -- https://example.com --dry-run
```

**To an InstaWP site** (connect over SSH and run in the WordPress folder)

```bash
curl -fsSL https://raw.githubusercontent.com/web-soudan/wp-cli-utility/main/reprint-instawp.sh | bash -s -- https://example.com --dry-run
```

Keep `bash -s --` as shown; without it, the options are not passed to the script. The source URL must come before the options.

### Copying the same site repeatedly (reprint-local-pull.sh)

If you always copy the same source site to the same Local site, `reprint-local-pull.sh` saves you from typing the site name and URL each time.

1. Make `reprint-local.sh` available as the `reprint-local` command.

   ```bash
   ln -s /path/to/wp-cli-utility/reprint-local.sh /usr/local/bin/reprint-local
   ```

2. Make a copy of `reprint-local-pull.sh`, and edit `SITE` (the folder name of the Local site) and `REMOTE` (the source URL) in it. If `REMOTE` contains a password, do not commit the file to a public repository.
3. Run your copy. A menu lets you choose whether to copy everything, only the database, or only the files.

   ```bash
   ./reprint-local-pull.sh
   ```

To skip the menu, add `--full` (everything), `--db-only`, or `--files-only`. Other options, such as `--dry-run`, also work.

### Registering a key on the first run

On the first run, the script creates a private key and displays a Migration Token. In the admin screen of the source site, open **Tools → Reprint Server**, paste the token, and click **Authorize client**. Then press Enter in the terminal to start the copy.

When you no longer need the key, you can revoke it on the same screen.

### Main options

Run a script with `--help` to see every option.

| Option | Description |
|---|---|
| `--dry-run` | Show what would be done, then exit |
| `--yes` | Skip the confirmation prompt |
| `--db-only` | Copy only the database (not available in `reprint-instawp.sh`) |
| `--files-only` | Copy only the files (not available in `reprint-instawp.sh`) |
| `--path=DIR` | Set the WordPress folder (not available in `reprint-local.sh`) |
| `--target-db=NAME` | Write to a database other than the one in `wp-config.php` |
| `--no-set-table-prefix` | Do not change `table_prefix` |
| `--no-link-wp-content` | Do not switch `wp-content` to the downloaded copy |

With `--files-only`, you can also limit which files are copied. For example, to download only the uploads:

```bash
./reprint-local.sh mysite https://example.com --files-only --include=:wp-uploads:
```

If the source site uses Basic authentication, write the URL as `https://user:pass@example.com`.

If a copy stops partway, run the same command again to resume it.

### What changes on the destination

- **`wp-content`**: It becomes a symlink to the downloaded `wp-content`. The original folder is kept as `wp-content.bak-<date and time>`. On servers where it cannot be replaced with a symlink, `reprint-rs.sh` uses `rsync` to sync the contents instead.
- **`wp-config.php`**: If the table prefix differs from the source, `table_prefix` is updated. If `WP_DEBUG` is on, `reprint-rs.sh` and `reprint-instawp.sh` also stop errors from being shown on screen. The original file is saved in the working folder listed below.
- **Login**: After copying the database, log in with a user account from the source site.

### Where private keys and other data are stored

Private keys and downloaded database data are stored in a working folder that is not accessible from the web.

| Script | Working folder |
|---|---|
| `reprint-local.sh` | `Local Sites/<site name>/app/reprint` |
| `reprint-rs.sh` | `~/reprint/<folder name>`, or `/tmp/reprint/<folder name>` if the home directory is not writable |
| `reprint-instawp.sh` | `private/reprint`, next to the WordPress folder |

If neither `private` nor the home directory is writable, `reprint-instawp.sh` creates a working folder with a hard-to-guess name inside the public folder. The script tells you when this happens. Delete the folder when you are finished.

## Other scripts

Change to the WordPress folder before running these scripts. Replace `/path/to/wp-cli-utility` with the location of this repository.

### get-remote-wp.sh

Restores an All-in-One WP Migration backup file (`.wpress`) from a URL. **This overwrites the current site.** It requires an All-in-One WP Migration extension that provides the `wp ai1wm url restore` command.

```bash
/path/to/wp-cli-utility/get-remote-wp.sh
```

### init.sh

Switches a new WordPress site to Japanese, sets the Japanese date format and time zone, and updates plugins, themes, and translations. The script asks whether to install plugins (such as WP Multibyte Patch) and import test content for checking themes. Importing the test content deletes the default post (ID 1).

```bash
/path/to/wp-cli-utility/init.sh
```

### check-wp.sh

Shows the site URL, WordPress version, administrator email address, and plugin list. It also lists any PHP files in `wp-content/uploads`. PHP files are not normally stored there, so check that any it finds are not malicious.

The script checks every site below the folder you run it in. To check several sites at once, run it in the folder that contains them.

```bash
/path/to/wp-cli-utility/check-wp.sh
```

### change-admin_email-address.sh

Changes the administrator email address. The script asks for the new address. Unlike a change made in the admin screen, it takes effect immediately, without opening a link in a confirmation email.

```bash
/path/to/wp-cli-utility/change-admin_email-address.sh
```

### add_redirect_rules.sh

Adds rules to the top of `.htaccess` that redirect requests for `wp-content/uploads` to the production site. The production version is shown even if the file also exists locally. Use `--delete` to remove the rules.

```bash
/path/to/wp-cli-utility/add_redirect_rules.sh https://example.com
/path/to/wp-cli-utility/add_redirect_rules.sh --delete
```

## Known issues

- **reprint-*.sh**: If the source URL starts with `http://`, `--insecure` alone is not enough: the scripts cannot create a key or switch `wp-content`. For `reprint-rs.sh` and `reprint-instawp.sh`, run `export REPRINT_INSECURE_TLS=1` first. The connection is not encrypted. This workaround does not work with `reprint-local.sh`, so use an `https://` URL instead.
