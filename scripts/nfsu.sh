#!/usr/bin/env bash
# Запуск Need for Speed: Underground (2003) на Orange Pi 4 Pro через Wine.
# Видео: программный llvmpipe (Vulkan-драйвер PowerVR недоступен 32-битному Wine).
# Звук: увеличенный буфер PulseAudio — без него DirectSound хрипит.
#
# Оптимизация: X рендерит кадр в 640x400 и растягивает его на панель 1024x600
# (xrandr --scale меньше единицы). Игра должна стоять в настройках на 640x480.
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
SCALE="0.625x0.6667"   # 1024x600 -> 640x400, физическую панель растягивает CRTC

# Запоминаем раскладку панели, чтобы вернуть её в точности как была.
PANEL_SAVE=$(mktemp /tmp/panel-save.XXXXXX)
dconf dump /org/mate/panel/ > "$PANEL_SAVE" 2>/dev/null

restore_display() {
  [ -n "${OUT:-}" ] && xrandr --output "$OUT" --scale 1x1 2>/dev/null
  # Возвращаем настройки панели и перезапускаем её — так она встаёт на место.
  if [ -s "${PANEL_SAVE:-}" ]; then
    dconf load /org/mate/panel/ < "$PANEL_SAVE" 2>/dev/null
  fi
  pkill -9 -x mate-panel 2>/dev/null
  sleep 1
  (setsid mate-panel >/dev/null 2>&1 &)
  pkill -9 -f "explorer.exe /desktop" 2>/dev/null
  wineserver -k 2>/dev/null
  rm -f "${PANEL_SAVE:-}" 2>/dev/null
}
trap restore_display EXIT INT TERM

# Кладём X в 640x400 — растянуто на весь экран аппаратно.
[ -n "${OUT:-}" ] && xrandr --output "$OUT" --scale "$SCALE" 2>/dev/null

# Панель MATE отнимает полосу сверху — на время игры прячем её (unmap), после выхода вернём.
for w in $(xdotool search --class mate-panel 2>/dev/null); do xdotool windowunmap "$w" 2>/dev/null; done
sleep 1

cd "$HOME/Games/Need For Speed Underground" || exit 1

pkill -9 -f "explorer.exe /desktop" 2>/dev/null
wineserver -k 2>/dev/null
sleep 1

# Разворачиваем окно на весь (уже уменьшенный) экран.
(
  for _ in $(seq 1 90); do
    win=$(xdotool search --name "NFS Underground" 2>/dev/null | head -1)
    if [ -n "$win" ]; then
      xdotool windowactivate --sync "$win" 2>/dev/null
      xdotool key alt+F10 2>/dev/null
      sleep 1
      state=$(xprop -id "$win" _NET_WM_STATE 2>/dev/null)
      case "$state" in
        *MAXIMIZED*) : ;;
        *) xdotool windowsize "$win" 640 400 2>/dev/null
           xdotool windowmove "$win" 0 0 2>/dev/null ;;
      esac
    fi
    sleep 3
  done
) &

wine speed.exe "$@"
exit 0
