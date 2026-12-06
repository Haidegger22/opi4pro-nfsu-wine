# Исправления и грабли

Собрано по живым прогонам: каждая проблема встречалась на этой плате.

## 1. Игра не стартует, в логе `glx: failed to create dri3 screen`

Wine пытается создать EGL/dri3-контекст, которого у PowerVR для 32-бит нет.

```bash
wine reg add "HKCU\\Software\\Wine\\X11 Driver" /v UseEGL /t REG_SZ /d N /f
```

Плюс обязательно `LIBGL_ALWAYS_SOFTWARE=1` — иначе Wine ищет аппаратный GL
и падает.

## 2. Хрип и треск в звуке

DirectSound по умолчанию работает с маленьким буфером.

```bash
wine reg add "HKCU\\Software\\Wine\\DirectSound" /v HelBuferLengthMS     /t REG_DWORD /d 100   /f
wine reg add "HKCU\\Software\\Wine\\DirectSound" /v DefaultSampleRate    /t REG_DWORD /d 48000 /f
wine reg add "HKCU\\Software\\Wine\\DirectSound" /v DefaultBitsPerSample /t REG_DWORD /d 16    /f
```

и в окружении: `PULSE_LATENCY_MSEC=60`.

Если хрип вернулся после смены вывода — в моде Extra Options выставить
`ForcedAudioSampleRate = 44100` (частота «плывёт» между 44,1 и 48 кГц).

## 3. Окно маленькое и с рамкой

Игра открывается окном ~646×512. Два решения:

```bash
# без рамки — через реестр
wine reg add "HKCU\\Software\\Wine\\X11 Driver" /v Decorated /t REG_SZ /d N /f

# развернуть после старта — через xdotool
xdotool search --name "NFS Underground" | head -1 | xargs -I{} xdotool key --window {} alt+F10
```

Если WM не разворачивает окно (игра выставляет подсказки размера) — задать размер
вручную: `xdotool windowsize <id> 800 480`.

## 4. После выхода не кликаются ярлыки на рабочем столе

Остаётся `explorer.exe /desktop` (виртуальный рабочий стол Wine) и перехватывает
ввод.

```bash
pkill -9 -f "explorer.exe /desktop"
wineserver -k
```

Это надо делать и перед запуском: остатки прошлой сессии мешают новой.

## 5. Свежий префикс зависает (`wineboot -u`)

На этой плате `wineboot` не завершается: процесс висит без окна и логов.
Обход — копия готового префикса (`cp -a ~/.wine-<рабочий> ~/.wine-nfsu`).

## 6. Мод не работает, машина «без тюнинга»

Файл `dinput8.dll` из папки игры должен подхватываться:

```bash
export WINEDLLOVERRIDES="dinput8=n,b"
```

Без этого Extra Options и widescreen-fix не применяются.

## 7. `pkill` убивает собственную команду

Классическая ловушка при автоматизации: `pkill -f "speed.exe"` убивает и оболочку,
в чьей командной строке встречается та же строка. Используйте шаблон, который
не совпадает сам с собой:

```bash
pkill -f "[s]peed.exe"        # скобки ломают совпадение с собственной командой
```

Но и это не спасает, если строка встречается в команде дважды — например,
в `pgrep ... | xargs kill` вместе с `echo "speed.exe"`. Тогда лучше убивать по PID.

## 8. Игра «встала» на чёрном экране при старте

Причина — попытка аппаратного рендера (см. `graphics-attempts.md`). Убедитесь,
что в окружении есть `LIBGL_ALWAYS_SOFTWARE=1`, а в реестре `UseEGL=N`.
Если включали DXVK/d3d8-to-d3d9 — удалите подложенные `d3d8.dll`/`d3d9.dll`
из папки игры: с ними запуск даёт белый экран.
