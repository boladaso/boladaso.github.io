#!/usr/bin/env bash
# Publica um release do app e atualiza o version.json do site.
#
# Uso:
#   ./scripts/publish-release.sh <apk> <versionCode> <versionName> [notas] [--dry-run]
#
# Exemplo:
#   ./scripts/publish-release.sh ~/VinyUi-Music-1.1.apk 2 1.1 "Correções de login"
#
# O que faz:
#   1. copia o APK para public/ (o GitHub Pages serve o arquivo);
#   2. calcula o SHA256;
#   3. reescreve public/version.json (versionCode, versionName, apkUrl, sha256, notes);
#   4. commita e faz push (o GitHub Pages publica e o app detecta na próxima abertura).
set -euo pipefail

SITE="https://boladaso.github.io/vinyuimusic"

APK="${1:-}"
VERSION_CODE="${2:-}"
VERSION_NAME="${3:-}"
NOTES="${4:-}"
DRY_RUN=0
for arg in "$@"; do [[ "$arg" == "--dry-run" ]] && DRY_RUN=1; done

if [[ -z "$APK" || -z "$VERSION_CODE" || -z "$VERSION_NAME" ]]; then
  echo "uso: $0 <apk> <versionCode> <versionName> [notas] [--dry-run]" >&2
  exit 1
fi
[[ -f "$APK" ]] || { echo "APK não encontrado: $APK" >&2; exit 1; }
[[ "$VERSION_CODE" =~ ^[0-9]+$ ]] || { echo "versionCode deve ser número" >&2; exit 1; }

cd "$(dirname "$0")/.."

APK_NAME="VinyUi-Music-${VERSION_NAME}.apk"
APK_URL="${SITE}/${APK_NAME}"
SHA=$(sha256sum "$APK" | cut -d' ' -f1)

echo "APK:          $APK"
echo "Versão:       $VERSION_NAME (code $VERSION_CODE)"
echo "SHA256:       $SHA"
echo "URL pública:  $APK_URL"

if [[ $DRY_RUN -eq 1 ]]; then
  echo "(dry-run: nada foi publicado)"
  exit 0
fi

cp "$APK" "public/$APK_NAME"

python3 - "$VERSION_CODE" "$VERSION_NAME" "$APK_URL" "$SHA" "$NOTES" <<'PY'
import datetime, json, pathlib, sys
code, name, url, sha, notes = sys.argv[1:6]
data = {
    "versionCode": int(code),
    "versionName": name,
    "apkUrl": url,
    "sha256": sha,
    "notes": notes or f"VinyUi Music {name}",
    "publishedAt": datetime.date.today().isoformat(),
}
p = pathlib.Path("public/version.json")
p.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
print(p.read_text(encoding="utf-8"))
PY

git add "public/$APK_NAME" public/version.json
git commit -m "Release $VERSION_NAME (versionCode $VERSION_CODE)"
git push origin main

echo "✅ Publicado: ${SITE}/version.json"
