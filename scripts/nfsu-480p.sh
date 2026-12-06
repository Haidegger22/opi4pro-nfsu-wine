#!/usr/bin/env bash
# NFSU (Windows, Wine/Hangover) в окне 480x272 с растяжением на весь экран 1024x600.
# Идея: X рендерит кадр в 480x272 и аппаратно растягивает на панель.
# Окно игры при этом остаётся оконным (без fullscreen), но занимает весь «маленький» экран.
set -u

export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"
export WINEPREFIX="$HOME/.wine-nfsu"
export WINEDLLOVERRIDES="dinput8=n,b"
export LIBGL_ALWAYS_SOFTWARE=1
export LP_NUM_THREADS=8
export PULSE_LATENCY_MSEC=60
export WINEDEBUG=-all

OUT=$(xrandr 2>/dev/null | awk '/ connected/{print $1; exit}')
# 1024x600 -> 480x272
SCALE="0.46875x0.45333"

PANEL_SAVE=$(mktemp /tmp/panel-save.XXXXXX)
dconf dump /org/mate/panel/ > "$PANEL_SAVE" 2>/dev/null

restore() {
  [ -n "${OUT:-}" ] && xrandr --output "$OUT" --scale 1x1 2>/dev/null
  if [ -s "${PANEL_SAVE:-}" ]; then dconf load /org/mate/panel/ < "$PANEL_SAVE" 2>/dev/null; fi
  pkill -9 -x mate-panel 2>/dev/null
  sleep 1
  (setsid mate-panel >/dev/null 2>&1 &)
  pkill -9 -f "explorer.exe /desktop" 2>/dev/null
  wineserver -k 2>/dev/null
  rm -f "${PANEL_SAVE:-}" 2>/dev/null
}
trap restore EXIT INT TERM

[ -n "${OUT:-}" ] && xrandr --output "$OUT" --scale "$SCALE" 2>/dev/null
for w in $(xdotool search --class mate-panel 2>/dev/null); do xdotool windowunmap "$w" 2>/dev/null; done
sleep 1

cd "$HOME/Games/Need For Speed Underground" || exit 1
pkill -9 -f "explorer.exe /desktop" 2>/dev/null
wineserver -k 2>/dev/null
sleep 1

(
  for _ in $(seq 1 90); do
    win=$(xdotool search --name "NFS Underground" 2>/dev/null | head -1)
    if [ -n "$win" ]; then
      xdotool windowactivate --sync "$win" 2>/dev/null
      xdotool key alt+F10 2>/dev/null
      sleep 1
      xdotool windowsize "$win" 480 272 2>/dev/null
      xdotool windowmove "$win" 0 0 2>/dev/null
    fi
    sleep 3
  done
) &

wine speed.exe "$@"
exit 0
