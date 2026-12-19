#!/usr/bin/env bash
# Bir dilde eksik anahtar varsa hata verir.
set -euo pipefail
rm -f untranslated.json
flutter gen-l10n
if [ -f untranslated.json ] && grep -q '"' untranslated.json; then
  echo "Eksik ceviri anahtarlari:"
  cat untranslated.json
  exit 1
fi
echo "Ceviriler tam."
