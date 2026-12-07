#!/bin/sh
# ロック画面も Span Image なら、その画像と色をデスクトップと同じにする（2026-12-07）。
# デスクトップで画像を変えたとき（main.qml の propagate）と、壁紙が読み込まれたときに呼ばれる。
# ロック画面が別の壁紙（org.kde.image など）なら何もしない。kscreenlockerrc は動作中に上書きされないので直接書いてよい。
#   lock-sync.sh <画像の URL> <色>
img=$1 col=$2
[ -n "$img" ] || exit 0
[ "$(kreadconfig6 --file kscreenlockerrc --group Greeter --key WallpaperPlugin)" = dev.yuya.spanimage ] || exit 0
set -- --file kscreenlockerrc --group Greeter --group Wallpaper --group dev.yuya.spanimage --group General
[ "$(kreadconfig6 "$@" --key Image)" = "$img" ] || kwriteconfig6 "$@" --key Image "$img"
[ -z "$col" ] || [ "$(kreadconfig6 "$@" --key Color)" = "$col" ] || kwriteconfig6 "$@" --key Color "$col"
