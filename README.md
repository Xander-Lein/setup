# setup

Набор безопасных сценариев для настройки ОС.

| Каталог | Назначение |
|---|---|
| [`windows_11/`](windows_11/) | Windows 11: winget, GitHub Releases, ассоциации и Explorer |
| [`cachyos/`](cachyos/) | Scaffold CachyOS для будущих Niri + Noctalia |

## Windows 11

```bat
cd setup\windows_11
setup_system.bat --group standard --verbose --no-reboot
```

Поддерживаются группы `minimal`, `standard` и `full`; по умолчанию используется
`standard`. Для проверки используйте `--dry-run`. Удаление приложений намеренно
не входит в smoke/acceptance запуск и требует отдельного явного действия.

Профили:

- `minimal` — Git, 7-Zip, KeePassXC, Python, Zen Browser, Throne, Cursor и
  `ai_workflow`;
- `standard` — minimal плюс Docker, GitHub CLI, Everything, Obsidian, Tailscale,
  Google Drive, qBittorrent, Widno, Platform Tools, VLC, Discord, Vencord и
  Steam;
- `full` — standard плюс Balena Etcher, AnyDesk, Godot, Krita, OBS Studio и
  Tableau.

Throne (VPN, TUN, routing **ai**): см.
[`windows_11/src/throne/README.md`](windows_11/src/throne/README.md).

## Cursor AI workflow

`ai_workflow` устанавливается как workflow-интеграция из
`windows_11/desired-apps.toml`. Setup запускает официальный
`install_and_autosync/install.ps1`, который выполняет первую синхронизацию и
регистрирует ежедневное обновление через Task Scheduler.
