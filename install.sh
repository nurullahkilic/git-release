#!/usr/bin/env bash
#
# git-release kurulum script'i.
#
#   curl -fsSL https://raw.githubusercontent.com/nurullahkilic/git-release/main/install.sh | bash
#
# Belirli bir sürümü kurmak için:
#   curl -fsSL https://raw.githubusercontent.com/nurullahkilic/git-release/main/install.sh | GIT_RELEASE_REF=v1.0.0 bash

set -euo pipefail

REPO="nurullahkilic/git-release"
REF="${GIT_RELEASE_REF:-main}"
SOURCE_URL="https://raw.githubusercontent.com/${REPO}/${REF}/git-release"
TARGET_DIR="${GIT_RELEASE_INSTALL_DIR:-${HOME}/.local/bin}"
TARGET="${TARGET_DIR}/git-release"
RC_FILE="${HOME}/.zshrc"

die() { printf '✖ %s\n' "$*" >&2; exit 1; }

command -v git >/dev/null 2>&1 || die "git bulunamadı."
command -v perl >/dev/null 2>&1 || die "perl bulunamadı."
command -v curl >/dev/null 2>&1 || die "curl bulunamadı."

TMP_FILE="$(mktemp)"
trap 'rm -f "$TMP_FILE"' EXIT

printf '› %s indiriliyor...\n' "$SOURCE_URL"
curl -fsSL "$SOURCE_URL" -o "$TMP_FILE" || die "İndirme başarısız oldu (ref: $REF)."
head -n 1 "$TMP_FILE" | grep -q '^#!.*bash' || die "İndirilen dosya beklenen script değil."
bash -n "$TMP_FILE" || die "İndirilen script'te sözdizimi hatası var."

mkdir -p "$TARGET_DIR"
cp "$TMP_FILE" "$TARGET"
chmod +x "$TARGET"
printf '✔ Kuruldu: %s (%s)\n' "$TARGET" "$("$TARGET" --version)"

case ":${PATH}:" in
    *":${TARGET_DIR}:"*) ;;
    *)
        if ! grep -qs '# git-release PATH' "$RC_FILE"; then
            printf '\n# git-release PATH\nexport PATH="%s:$PATH"\n' "$TARGET_DIR" >>"$RC_FILE"
            printf '✔ %s dosyasına PATH eklendi\n' "$RC_FILE"
        fi
        printf '! Yeni bir terminal açın ya da şunu çalıştırın: source %s\n' "$RC_FILE"
        ;;
esac

printf '\nKullanım: git release develop   (yardım: git release --help)\n'
