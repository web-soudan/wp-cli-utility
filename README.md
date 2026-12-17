# wp-cli-utility

日本語 | [English](README.en.md)

WP-CLI を使って、WordPress サイトのコピーや初期設定、点検を行うシェルスクリプト集です。

| スクリプト | 用途 |
|---|---|
| [reprint-local.sh](reprint-local.sh) | 公開中のサイトを、[Local](https://localwp.com/) のサイトにコピーする |
| [reprint-local-pull.sh](reprint-local-pull.sh) | 決まったサイトを、`reprint-local.sh` で繰り返しコピーする |
| [reprint-rs.sh](reprint-rs.sh) | 公開中のサイトを、共用レンタルサーバーのサイトにコピーする |
| [reprint-instawp.sh](reprint-instawp.sh) | 公開中のサイトを、InstaWP のサイトにコピーする |
| [get-remote-wp.sh](get-remote-wp.sh) | All-in-One WP Migration のバックアップを URL から復元する |
| [init.sh](init.sh) | 新しい WordPress の初期設定をする |
| [check-wp.sh](check-wp.sh) | サイトの基本情報と、アップロードフォルダ内の PHP ファイルを調べる |
| [change-admin_email-address.sh](change-admin_email-address.sh) | 管理者メールアドレスを変更する |
| [add_redirect_rules.sh](add_redirect_rules.sh) | 画像などのアップロードファイルを、本番サイトへリダイレクトする |

どのスクリプトにも [WP-CLI](https://wp-cli.org/)（`wp` コマンド）が必要です（`add_redirect_rules.sh` を除く）。

## サイトをコピーする（reprint-*.sh）

[reprint](https://github.com/WordPress/reprint) を使って、コピー元のファイルと DB を取得します。コピー先の DB 接続情報とサイト URL は、スクリプトが `wp-config.php` と DB から読み取ります。

> [!WARNING]
> コピー先の DB にある同名のテーブルは、コピー元の内容で上書きされます。DB のバックアップは自動では作られないので、残したいデータがあれば先に保存してください。

### 準備

1. コピー元の WordPress に、[Reprint Server プラグイン](https://wordpress.org/plugins/reprint/)をインストールして有効化します。
2. コピー先に、空の WordPress を用意します。

`reprint.phar` は、初回実行時に自動でダウンロードされます。

### 実行する

まず `--dry-run` を付けて、書き込み先と実行内容を確認してください。問題なければ、`--dry-run` を外して実行します。

**Local のサイトへ**（Mac で実行。Local でサイトを起動しておきます）

```bash
./reprint-local.sh mysite https://example.com --dry-run
```

`mysite` は `Local Sites` の中にあるフォルダ名です。Local のサイト内でコマンドを実行する `local-wp` が `/usr/local/bin/local-wp` に必要です。このリポジトリには含まれていません。別の場所にある場合は、環境変数 `LOCAL_WP` で指定します。

**共用レンタルサーバーのサイトへ**（SSH で入り、WordPress のフォルダで実行）

```bash
curl -fsSL https://raw.githubusercontent.com/web-soudan/wp-cli-utility/main/reprint-rs.sh | bash -s -- https://example.com --dry-run
```

**InstaWP のサイトへ**（SSH で入り、WordPress のフォルダで実行）

```bash
curl -fsSL https://raw.githubusercontent.com/web-soudan/wp-cli-utility/main/reprint-instawp.sh | bash -s -- https://example.com --dry-run
```

`bash -s --` を省くと、オプションがスクリプトに渡りません。また、コピー元の URL はオプションより前に書いてください。

### 同じサイトを繰り返しコピーする（reprint-local-pull.sh）

コピー元と Local のサイトの組み合わせが決まっているときは、`reprint-local-pull.sh` を使うと、サイト名と URL を毎回入力せずに済みます。

1. `reprint-local.sh` を、`reprint-local` コマンドとして使えるようにします。

   ```bash
   ln -s /path/to/wp-cli-utility/reprint-local.sh /usr/local/bin/reprint-local
   ```

2. `reprint-local-pull.sh` をコピーし、ファイル内の `SITE`（Local のサイトのフォルダ名）と `REMOTE`（コピー元の URL）を書き換えます。`REMOTE` にパスワードを書いたファイルは、公開リポジトリにコミットしないでください。
3. コピーしたファイルを実行します。両方、DB だけ、ファイルだけのどれをコピーするかを、メニューで選べます。

   ```bash
   ./reprint-local-pull.sh
   ```

`--full`（両方）、`--db-only`、`--files-only` を付けると、メニューを省けます。`--dry-run` などのほかのオプションも使えます。

### 初回は鍵を登録する

初回は秘密鍵が作られ、Migration Token が表示されます。コピー元の管理画面で「ツール → Reprint Server」を開き、この Token を貼り付けて「Authorize client」を押してください。登録後に Enter を押すと、コピーが始まります。

コピーが終わって使わなくなった鍵は、同じ画面で登録を取り消せます。

### 主なオプション

すべてのオプションは `--help` で確認できます。

| オプション | 内容 |
|---|---|
| `--dry-run` | 実行内容を表示するだけで終了する |
| `--yes` | 確認を省略する |
| `--db-only` | DB だけをコピーする（`reprint-instawp.sh` は未対応） |
| `--files-only` | ファイルだけをコピーする（`reprint-instawp.sh` は未対応） |
| `--path=DIR` | WordPress のフォルダを指定する（`reprint-local.sh` には無い） |
| `--target-db=NAME` | `wp-config.php` とは別の DB に書き込む |
| `--no-set-table-prefix` | `table_prefix` を変更しない |
| `--no-link-wp-content` | `wp-content` を切り替えない |

`--files-only` では、対象を絞ることもできます。たとえば、アップロードファイルだけを取得するには次のようにします。

```bash
./reprint-local.sh mysite https://example.com --files-only --include=:wp-uploads:
```

コピー元に Basic 認証がある場合は、URL を `https://user:pass@example.com` の形で書きます。

途中で止まったときは、同じコマンドをもう一度実行すると続きから再開します。

### コピー先で変わるもの

- **`wp-content`**: 取得した `wp-content` への symlink に変わります。元のフォルダは `wp-content.bak-<日時>` として残ります。symlink にできないサーバーでは、`reprint-rs.sh` が `rsync` で中身を同期します。
- **`wp-config.php`**: テーブルの接頭辞がコピー元と違う場合、`table_prefix` を書き換えます。`reprint-rs.sh` と `reprint-instawp.sh` は、`WP_DEBUG` が有効ならエラーを画面に出さない設定にします。変更前のファイルは、下の作業フォルダに残ります。
- **ログイン**: DB をコピーした後は、コピー元のユーザーでログインします。

### 秘密鍵などの置き場所

秘密鍵や取得した DB のデータは、Web から見えない作業フォルダに置かれます。

| スクリプト | 作業フォルダ |
|---|---|
| `reprint-local.sh` | `Local Sites/<サイト名>/app/reprint` |
| `reprint-rs.sh` | `~/reprint/<フォルダ名>`。ホームに書き込めなければ `/tmp/reprint/<フォルダ名>` |
| `reprint-instawp.sh` | WordPress のフォルダと同じ階層の `private/reprint` |

`reprint-instawp.sh` は、`private` にもホームにも書き込めない場合だけ、公開フォルダ内に推測されにくい名前の作業フォルダを作ります。その場合は実行時に案内が出るので、使い終わったら削除してください。

## その他のスクリプト

WordPress のフォルダに移動してから実行します。以下の `/path/to/wp-cli-utility` は、このリポジトリを置いた場所に読み替えてください。

### get-remote-wp.sh

All-in-One WP Migration のバックアップファイル（`.wpress`）を、URL を指定して復元します。**今のサイトの内容は上書きされます。** `wp ai1wm url restore` コマンドが使える All-in-One WP Migration の拡張が必要です。

```bash
/path/to/wp-cli-utility/get-remote-wp.sh
```

### init.sh

新しく作った WordPress を日本語に切り替え、日本の日付形式とタイムゾーンを設定し、プラグイン・テーマ・翻訳を更新します。プラグイン（WP Multibyte Patch など）とテーマ確認用のテストデータを入れるかどうかは、実行時に選べます。テストデータを入れると、最初からある投稿（ID 1）は削除されます。

```bash
/path/to/wp-cli-utility/init.sh
```

### check-wp.sh

サイト URL、WordPress のバージョン、管理者メールアドレス、プラグインの一覧を表示します。`wp-content/uploads` に PHP ファイルがあれば、それも表示します。通常このフォルダに PHP ファイルは置かれないため、見つかったら不正なファイルでないか確認してください。

実行したフォルダより下にあるサイトをすべて調べるので、複数のサイトが入ったフォルダで実行すれば、まとめて確認できます。

```bash
/path/to/wp-cli-utility/check-wp.sh
```

### change-admin_email-address.sh

管理者メールアドレスを変更します。新しいアドレスは実行時に入力します。管理画面での変更と違い、確認メールのリンクを開かなくてもすぐに反映されます。

```bash
/path/to/wp-cli-utility/change-admin_email-address.sh
```

### add_redirect_rules.sh

`wp-content/uploads` へのアクセスを本番サイトへリダイレクトする設定を、`.htaccess` の先頭に追加します。手元にファイルがある場合も、本番サイトのものが表示されます。`--delete` で設定を取り除けます。

```bash
/path/to/wp-cli-utility/add_redirect_rules.sh https://example.com
/path/to/wp-cli-utility/add_redirect_rules.sh --delete
```

## 既知の問題

- **reprint-*.sh**: コピー元が `http://` の場合、`--insecure` を付けるだけでは鍵の作成や `wp-content` の切り替えができません。`reprint-rs.sh` と `reprint-instawp.sh` では、先に `export REPRINT_INSECURE_TLS=1` を実行すると避けられます（通信は暗号化されません）。`reprint-local.sh` ではこの方法が効かないため、`https://` の URL を使ってください。
