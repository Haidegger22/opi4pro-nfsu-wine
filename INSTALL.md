# Установка NFSU (2003) на ARM64 через Wine Hangover

Все команды — от обычного пользователя. Путь `$HOME` подставьте свой.

## 0. Что понадобится

- ARM64-плата с Wine Hangover (проверено на Orange Pi 4 Pro, wine-11.16);
- ~3 ГБ на диске (репак 800 МБ + распакованная игра 1,4 ГБ + префикс);
- **рабочий Wine-префикс**, созданный ранее (см. шаг 2 — почему не с нуля);
- желательно NVMe: игра грузит большие VIV-архивы.

## 1. Файлы игры

```bash
mkdir -p ~/Downloads ~/"Games/Need For Speed Underground"
cd ~/Downloads
curl -L -C - --retry 3 -o NFSU1.7z \
  "https://archive.org/download/need-for-speed-underground_202512/Need%20For%20Speed%20-%20Underground.7z"
7z x NFSU1.7z -o"$HOME/Games" -y
```

Репак содержит патч 1.4, widescreen-fix и мод **Extra Options** (в нём же
отключаются эффекты). В каталоге игры появляется `dinput8.dll` — это часть мода,
её нельзя удалять.

> Если образ качается через VPN и обрывается — качайте напрямую по Wi-Fi:
> `curl --interface wlan0 -C - ...`. На этой плате VPN стабильно рвал большие файлы.

## 2. Префикс Wine

**Не создавайте префикс через `wineboot -u`** — на этой плате свежий wineboot
зависает (процесс жив, окно не появляется, в логах тишина). Рабочий способ —
копия уже существующего префикса:

```bash
cp -a ~/.wine-worms-hangover ~/.wine-nfsu
```

Подойдёт любой префикс, в котором уже работала 32-битная игра. Если такого нет —
создайте его на другой машине/в другой раз и перенесите каталог.

## 3. Настройки реестра

Без них игра либо не стартует, либо хрипит звуком.

```bash
export WINEPREFIX=~/.wine-nfsu
export DISPLAY=:0 XAUTHORITY=$HOME/.Xauthority
export WINEDEBUG=-all

# X11: без EGL и без рамки окна
wine reg add "HKCU\\Software\\Wine\\X11 Driver" /v UseEGL    /t REG_SZ    /d N /f
wine reg add "HKCU\\Software\\Wine\\X11 Driver" /v Decorated /t REG_SZ    /d N /f

# DirectSound: большой буфер и 48 кГц — иначе треск и хрип
wine reg add "HKCU\\Software\\Wine\\DirectSound" /v HelBuferLengthMS    /t REG_DWORD /d 100   /f
wine reg add "HKCU\\Software\\Wine\\DirectSound" /v DefaultSampleRate   /t REG_DWORD /d 48000 /f
wine reg add "HKCU\\Software\\Wine\\DirectSound" /v DefaultBitsPerSample /t REG_DWORD /d 16    /f
```

## 4. Переменные запуска

```bash
export WINEPREFIX="$HOME/.wine-nfsu"
export WINEDLLOVERRIDES="dinput8=n,b"   # мод-дллка из папки игры
export LIBGL_ALWAYS_SOFTWARE=1          # llvmpipe: GPU для 32-бит Wine недоступен
export LP_NUM_THREADS=8                 # потоков растеризации
export PULSE_LATENCY_MSEC=60            # без него звук «догоняет» и хрипит
export WINEDEBUG=-all
```

## 5. Запуск

```bash
cd "$HOME/Games/Need For Speed Underground"
wine speed.exe
```

Первый запуск — 30–60 секунд (llvmpipe компилирует шейдеры). Окно по умолчанию
маленькое и с рамкой; как развернуть — см. `docs/fixes.md`.

## 6. Настройки в игре

Игра хранит их не в реестре, а в префиксе:

```
~/.wine-nfsu/drive_c/ProgramData/NFS Underground/123.cfg
```

Ключевые строки (минимальная графика):

```ini
BPP: 32
RES: 0            ; индекс разрешения, 0 — самое низкое
PERFORMANCE: 0
ENVMAP: 0
WORLDENVMAP: 0
SHADOW: 0
CARLIGHTING: 1    ; подсветку машин можно оставить
ROADREFLECTION: 0
FOG: 0
MOTIONBLUR: 0
LIGHTSTREAKS: 0
LIGHTGLOW: 0
PARTICLESYSTEMS: 0
DEPTHOFFIELD: 0
WorldLOD: 0
CarLOD: 0
SOUNDPERF: 100
```

В Extra Options дополнительно выставляется `ForcedAudioSampleRate = 44100`,
если игра начала хрипеть после смены устройства вывода.

## 7. Корректное завершение

Перед запуском и после выхода убивайте службы Wine, иначе `explorer.exe /desktop`
остаётся висеть и перехватывает ввод (перестают работать клики на рабочем столе):

```bash
pkill -9 -f "explorer.exe /desktop"
wineserver -k
```

## 8. Что дальше

- исправления и грабли: [docs/fixes.md](docs/fixes.md);
- почему не удалось включить GPU: [docs/graphics-attempts.md](docs/graphics-attempts.md);
- замеры и трюк с 480×272: [docs/performance.md](docs/performance.md).
