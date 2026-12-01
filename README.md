# setup

Набор безопасных сценариев для настройки ОС.

| Каталог | Назначение |
|---|---|
| [`windows_11/`](windows_11/) | Windows 11: winget, GitHub Releases, языки и ассоциации |
| [`cachyos/`](cachyos/) | Scaffold CachyOS для будущих Niri + Noctalia |

## Windows 11

```bat
cd setup\windows_11
setup_system.bat --group full --verbose --no-reboot
```

Поддерживаются группы `minimal` и `full`; по умолчанию используется `full`. Для проверки используйте `--dry-run`. Удаление приложений намеренно не входит в smoke/acceptance запуск и требует отдельного явного действия.

## Cursor AI workflow

Скрипт `windows_11/src/link_ai_workflow_cursor.ps1` только подключает GitHub/ai_workflow к проекту и не меняет настройки редактора.
