#!/usr/bin/env bash
#
# コピー元サイトを local の local-example に取り込む（reprint-local のラッパー）
#
#   ./reprint-local-pull.sh               メニューでコピー対象を選ぶ
#   ./reprint-local-pull.sh --full        フル（DB + ファイル）
#   ./reprint-local-pull.sh --db-only     DB だけ
#   ./reprint-local-pull.sh --files-only  ファイルだけ（--file-only でも可）
#
# それ以外の引数（--dry-run, --yes など）はそのまま reprint-local に渡す。
#
# 準備:
#   1. reprint-local.sh を reprint-local コマンドとして実行できるよう、シンボリックリンクを張る
#        ln -s /path/to/wp-cli-utility/reprint-local.sh /usr/local/bin/reprint-local
#   2. このファイルをコピーし、下の SITE（Local Sites 内のフォルダ名）と REMOTE（コピー元の URL）を書き換える
#      REMOTE に Basic 認証のパスワードなどを書いたファイルは、公開リポジトリにコミットしない
#
set -euo pipefail

SITE="local-example"
REMOTE="https://example.com"

MODE=""
ARGS=()

set_mode() {
  if [[ -n "$MODE" && "$MODE" != "$1" ]]; then
    echo "✗ --full / --db-only / --files-only は同時に指定できません" >&2
    exit 1
  fi
  MODE="$1"
}

while [[ $# -gt 0 ]]; do
  case "$1" in
    --full)                   set_mode full ;;
    --db-only)                set_mode db ;;
    --files-only|--file-only) set_mode files ;;
    -h|--help)                exec reprint-local --help ;;
    --)                       ARGS+=("$@"); break ;;
    *)                        ARGS+=("$1") ;;
  esac
  shift
done

# 指定がなければメニューを出す（端末以外からの実行では、従来どおりフル）
if [[ -z "$MODE" && -t 0 ]]; then
  echo "コピー対象を選んでください:"
  echo "  1) フル（DB + ファイル）"
  echo "  2) DB だけ（--db-only）"
  echo "  3) ファイルだけ（--files-only）"
  echo "  q) 中止"
  while [[ -z "$MODE" ]]; do
    read -r -p "番号: " choice || { echo; exit 1; }
    case "$choice" in
      1)   MODE=full ;;
      2)   MODE=db ;;
      3)   MODE=files ;;
      q|Q) echo "中止しました"; exit 0 ;;
      *)   echo "1 / 2 / 3 / q のどれかを入力してください" ;;
    esac
  done
fi

CMD=(reprint-local "$SITE" "$REMOTE")
case "$MODE" in
  db)    CMD+=(--db-only) ;;
  files) CMD+=(--files-only) ;;
esac

exec "${CMD[@]}" ${ARGS[@]+"${ARGS[@]}"}
