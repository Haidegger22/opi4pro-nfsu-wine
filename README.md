# Need for Speed: Underground (2003) на Orange Pi 4 Pro через Wine Hangover

Установка PC-версии NFSU на ARM64-плату с GPU PowerVR B-Series: что работает,
что не работает и какие исправления пришлось применить по пути.

Проверено на живой плате: Debian 13 Trixie, ядро 6.6.98, Wine **11.16 (Hangover)**,
панель 1024×600.

## Сразу итог

- **Запускается и играбельно «на посмотреть»** — но только через программный
  рендер llvmpipe: 6–7 FPS в гонке, 315–390 % CPU.
- **GPU PowerVR для 32-битного Wine недоступен.** Все попытки отдать рендер
  видеокарте упираются в ограничение 32-битных указателей. Подробности —
  в [docs/graphics-attempts.md](docs/graphics-attempts.md).
- Для реальной игры на этой плате лучше PSP-версия (см. репозиторий про PPSSPP).

## Содержимое

- [INSTALL.md](INSTALL.md) — пошаговая установка: префикс, игра, реестр, запуск.
- [docs/fixes.md](docs/fixes.md) — все исправления: звук, окно, EGL, зависания, ввод.
- [docs/graphics-attempts.md](docs/graphics-attempts.md) — почему GPU не помог (wined3d, DXVK, d3d8to9).
- [docs/performance.md](docs/performance.md) — замеры FPS и CPU, трюк с низким разрешением.
- [scripts/](scripts/) — рабочие скрипты запуска.

## Быстрый старт

```bash
bash scripts/install-nfsu.sh     # префикс + игра + реестр + ярлык
bash ~/.local/bin/nfsu.sh        # запуск
```

## Совместимость

| Компонент | Значение |
|---|---|
| Плата | Orange Pi 4 Pro (A733, sun60iw2) |
| ОС | Debian 13 Trixie, ядро 6.6.98 |
| Wine | 11.16 (Hangover), ARM64 |
| Рендер | llvmpipe (CPU), 32-бит |
| Игра | NFSU 2003, патч 1.4, widescreen fix, Extra Options |

Лицензия на тексты и скрипты: MIT. Файлы игры не распространяются.
