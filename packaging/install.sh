#!/bin/sh
# ParadoksGram: foydalanuvchi uchun o'rnatuvchi (root shart emas)
set -eu

DIR="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.local/opt/ParadoksGram"
APPS="$HOME/.local/share/applications"
ICONS="$HOME/.local/share/icons/hicolor/256x256/apps"

[ -f "$DIR/Telegram" ] || { echo "Xato: $DIR/Telegram topilmadi." >&2; exit 1; }
[ -f "$DIR/paradoksgram.desktop" ] || { echo "Xato: paradoksgram.desktop topilmadi." >&2; exit 1; }

# .desktop faylining Exec qatori uchun yo'lda xavfli belgilar bo'lmasligi shart.
case "$DEST" in
  *'"'* | *'\'* | *'$'* | *'`'* | *'%'* | *'
'*)
    echo "Xato: HOME yo'lida qo'llab-quvvatlanmaydigan belgi bor: $DEST" >&2
    exit 1 ;;
esac

mkdir -p "$DEST" "$APPS" "$ICONS"
cp "$DIR/Telegram" "$DEST/Telegram"
chmod +x "$DEST/Telegram"
if [ -f "$DIR/paradoksgram.png" ]; then
  cp "$DIR/paradoksgram.png" "$ICONS/paradoksgram.png"
fi

# sed o'rniga awk: yo'ldagi '|', '&' va bo'shliqlar almashtirishni buzmaydi.
# Yo'l qo'shtirnoq ichiga olinadi, shuning uchun bo'shliqli HOME ham ishlaydi.
EXEC_PATH="$DEST/Telegram" awk '
  { i = index($0, "@EXEC@")
    if (i) $0 = substr($0, 1, i - 1) "\"" ENVIRON["EXEC_PATH"] "\"" substr($0, i + 6)
    print }
' "$DIR/paradoksgram.desktop" > "$APPS/paradoksgram.desktop"
chmod 644 "$APPS/paradoksgram.desktop"

update-desktop-database "$APPS" >/dev/null 2>&1 || true
gtk-update-icon-cache -q "$HOME/.local/share/icons/hicolor" >/dev/null 2>&1 || true

echo "ParadoksGram o'rnatildi: $DEST"
echo "Ilovalar menyusidan ochishingiz mumkin."
