#!/bin/bash
# lock-sync.sh の試験。Podman の中で HOME を一時フォルダにして動かす（本物の設定には触らない）。
#   podman run --rm -v "$PWD":/src:ro,Z registry.fedoraproject.org/fedora-toolbox:44 bash /src/tests/test-lock-sync.sh
# 1 つ目の引数で別の lock-sync.sh を試せる（直す前の確認用）
set -u
command -v kwriteconfig6 >/dev/null || dnf -y -q install kf6-kconfig >/dev/null 2>&1
S=${1:-/src/package/contents/code/lock-sync.sh}
export HOME=$(mktemp -d) XDG_CONFIG_HOME=
fail=0
check() { if [ "$2" = "$3" ]; then echo "OK  $1"; else echo "NG  $1（期待: $3 / 実際: $2）"; fail=1; fi; }
G=(--file kscreenlockerrc --group Greeter --group Wallpaper --group dev.yuya.spanimage --group General)

# 1. ロック画面が Span Image → 画像と色が揃う
kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin dev.yuya.spanimage
sh "$S" "file:///usr/share/wallpapers/Next/" "#112233"
check "Span Image: 画像が揃う" "$(kreadconfig6 "${G[@]}" --key Image)" "file:///usr/share/wallpapers/Next/"
check "Span Image: 色が揃う" "$(kreadconfig6 "${G[@]}" --key Color)" "#112233"

# 2. 空白や ' を含む画像の場所
sh "$S" "file:///home/u/Pictures/my wall's.jpg" "#112233"
check "変わった名前の画像も揃う" "$(kreadconfig6 "${G[@]}" --key Image)" "file:///home/u/Pictures/my wall's.jpg"

# 3. 色が空なら色は変えない
sh "$S" "file:///a.png" ""
check "色が空なら色は残す" "$(kreadconfig6 "${G[@]}" --key Color)" "#112233"

# 4. ロック画面が別の壁紙なら何もしない
kwriteconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin org.kde.image
sh "$S" "file:///b.png" "#445566"
check "別の壁紙: 触らない" "$(kreadconfig6 "${G[@]}" --key Image)" "file:///a.png"
check "別の壁紙: 設定の種類も変えない" "$(kreadconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin)" "org.kde.image"

[ $fail = 0 ] && echo "合格" || echo "失敗あり"
exit $fail
