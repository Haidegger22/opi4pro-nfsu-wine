#!/usr/bin/env bash
# Установка Need for Speed: Underground (2003) под Wine Hangover на ARM64.
# Требует: готовый Wine-префикс с работавшей 32-битной игрой (см. INSTALL.md).
set -euo pipefail

GAME_DIR="$HOME/Games/Need For Speed Underground"
PREFIX="$HOME/.wine-nfsu"
SRC_PREFIX="${SRC_PREFIX:-$HOME/.wine-worms-hangover}"   # откуда копировать префикс

echo "== 1/4 префикс"
if [ -d "$PREFIX" ]; then
  echo "   уже есть: $PREFIX (не трогаю)"
else
  if [ ! -d "$SRC_PREFIX" ]; then
    echo "   ОШИБКА: нет донорского префикса $SRC_PREFIX"
    echo "   Укажите свой: SRC_PREFIX=/path/to/prefix bash install-nfsu.sh"
    echo "   (свежий wineboot -u на этой плате зависает — см. docs/fixes.md)"
    exit 1
  fi
  cp -a "$SRC_PREFIX" "$PREFIX"
  echo "   скопирован из $SRC_PREFIX"
fi

echo "== 2/4 реестр"
export WINEPREFIX="$PREFIX" DISPLAY="${DISPLAY:-:0}" XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}" WINEDEBUG=-all
wine reg add "HKCU\\Software\\Wine\\X11 Driver" /v UseEGL    /t REG_SZ    /d N /f >/dev/null
wine reg add "HKCU\\Software\\Wine\\X11 Driver" /v Decorated /t REG_SZ    /d N /f >/dev/null
wine reg add "HKCU\\Software\\Wine\\DirectSound" /v HelBuferLengthMS     /t REG_DWORD /d 100   /f >/dev/null
wine reg add "HKCU\\Software\\Wine\\DirectSound" /v DefaultSampleRate    /t REG_DWORD /d 48000 /f >/dev/null
wine reg add "HKCU\\Software\\Wine\\DirectSound" /v DefaultBitsPerSample /t REG_DWORD /d 16    /f >/dev/null
echo "   готово"

echo "== 3/4 игра"
if [ ! -f "$GAME_DIR/speed.exe" ]; then
  echo "   ОШИБКА: нет $GAME_DIR/speed.exe"
  echo "   Скачайте и распакуйте репак (см. INSTALL.md, шаг 1)"
  exit 1
fi
echo "   найдена: $GAME_DIR"

echo "== 4/4 скрипты запуска"
mkdir -p "$HOME/.local/bin"
install -m755 "$(dirname "$0")/nfsu.sh" "$HOME/.local/bin/nfsu.sh"
install -m755 "$(dirname "$0")/nfsu-480p.sh" "$HOME/.local/bin/nfsu-480p.sh"
echo "   ~/.local/bin/nfsu.sh        — окно 800x480, развёрнуто"
echo "   ~/.local/bin/nfsu-480p.sh   — 480x272 с растяжением на весь экран"

echo
echo "Готово. Запуск: bash ~/.local/bin/nfsu.sh"
