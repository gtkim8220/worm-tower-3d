#!/bin/bash
# 그림·소리 만들기 → Godot 가져오기 → 웹 내보내기 → 압축해서 public/ 에 넣기
# 사용법: tools/build.sh [--art]   (--art: 모델·텍스처·소리를 처음부터 다시 만듦)
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT=${GODOT:-godot}
command -v "$GODOT" >/dev/null || { echo "Godot 4.8과 웹 내보내기 템플릿이 필요합니다 (GODOT=경로 로 지정 가능)"; exit 1; }
if [ "${1:-}" = "--art" ] || ! ls godot/art/models/*.obj >/dev/null 2>&1; then
  mkdir -p godot/art/{models,tex,icons,sfx}
  p=()
  for a in characters creatures textures sounds icons "world island" "world nature" "world props" "world items" "world steps"; do set -- $a; node "tools/art/$1.mjs" ${2:-} >/dev/null & p+=($!); done
  for i in "${p[@]}"; do wait "$i"; done
fi
"$GODOT" --headless --path godot --import >/dev/null 2>&1 || true   # 새 파일이 많으면 한 번에 다 못 가져올 때가 있어 두 번
"$GODOT" --headless --path godot --import 2>&1 | grep -E "^(SCRIPT )?ERROR" && exit 1
rm -rf build/web; mkdir -p build/web
"$GODOT" --headless --path godot --export-release Web ../build/web/index.html 2>&1 | tee build/export.log | grep -E "ERROR|rror:" && exit 1
[ -s build/web/index.wasm ] && [ -s build/web/index.pck ]
cp godot/art/icons/app.svg build/web/icon.svg
mkdir -p public
node -e '
const fs=require("fs"),z=require("zlib"),d="build/web/",o="public/";
for(const f of fs.readdirSync(o))if(/^(index|icon)\./.test(f))fs.unlinkSync(o+f);
for(const f of fs.readdirSync(d)){const b=fs.readFileSync(d+f),big=/\.(wasm|pck|js)$/.test(f);
 const g=big?z.gzipSync(b,{level:9}):b;fs.writeFileSync(o+f+(big?".gz":""),g);console.log(f.padEnd(34),(b.length/1e6).toFixed(2)+"MB →",(g.length/1e6).toFixed(2)+"MB")}'
