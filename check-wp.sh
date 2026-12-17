#!/bin/bash

set -e

# 検索対象のディレクトリをセット
search_dir="./"

# 1 サイト分の情報を表示する関数
execute_wp_commands() {
    local wp_dir=$1

    echo --------------------------------------------------
    echo "Executing commands in $wp_dir"
    echo "SiteURL : $(wp option get home --path="$wp_dir")"
    echo "Version : $(wp core version --path="$wp_dir")"
    echo "admin_email : $(wp option get admin_email --path="$wp_dir")"
#    wp core verify-checksums --path="$wp_dir"
#    wp plugin verify-checksums --all --path="$wp_dir"
    if [ -d "$wp_dir/wp-content/uploads" ]; then
        find "$wp_dir/wp-content/uploads/" -name "*.php"
    fi
    wp plugin list --format=table --path="$wp_dir"
    echo --------------------------------------------------
}

# 再帰的にwp-config.phpが存在するディレクトリを検索
find "$search_dir" -type f -name "wp-config.php" | while read -r wp_config; do
    # wp-config.phpが存在するディレクトリを取得
    wp_dir=$(dirname "$wp_config")

    # 1 つのサイトで失敗しても残りのサイトを調べる（エラーは wp が表示する）。
    # wp が標準入力からサイトの一覧を読み取ってしまわないよう、/dev/null を渡す
    execute_wp_commands "$wp_dir" < /dev/null || true
done
