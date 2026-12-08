# Windows 11 setup

Безопасные точки входа:

- `setup_system.bat` — полный setup;
- `download_desired_apps.bat` — установка приложений;
- `update_desired_apps.bat` — обновление приложений;
- `apply_settings_to_desired_apps.bat` — файловые ассоциации и вид Explorer.

Все основные entrypoints поддерживают `--dry-run`, `--verbose`; setup/apply также поддерживают `--no-reboot`. `download`, `update` и `setup` поддерживают `--group minimal|standard|full`. По умолчанию выбирается `standard`.

Профили:

- `minimal` — Git, 7-Zip, KeePassXC, Python, Zen Browser, Throne, Cursor и
  `ai_workflow`;
- `standard` — minimal плюс Docker, GitHub CLI, Everything, Obsidian, Tailscale,
  Google Drive, qBittorrent, Widno, Platform Tools, VLC, Discord, Vencord и
  Steam;
- `full` — standard плюс Balena Etcher, AnyDesk, Godot, Krita, OBS Studio и
  Tableau.

Throne ставится через winget. Маршрутизация **ai** — ссылка в `src/throne/routing-ai.txt`;
галочки, TUN и импорт ссылки — **один раз вручную** по [`src/throne/README.md`](src/throne/README.md)
(API не нужен).

`apply_settings` только запускает `Throne.exe`, если он ещё не работает. Языки Windows setup не меняет.

`setup_system.bat` также задаёт для стандартного вида Проводника отсутствие
группировки и сортировку по имени по возрастанию. Для уже открытых окон
Проводника изменения могут стать видны после их закрытия и повторного открытия.

Удаление приложений выполняется только через `delete_desired_apps.bat` по явному действию пользователя и не запускается тестами.

`desired-apps.toml` использует единые `[[apps]]` records. У каждой записи есть
`id`, `description`, `source` и `groups`; GitHub-приложения дополнительно
содержат `repository` и `asset_glob`. Настройки приложения находятся рядом
с ним в `[[apps.settings]]`.

`ai_workflow` входит в `desired-apps.toml` как workflow-интеграция. При
`download_desired_apps.bat` или `setup_system.bat` репозиторий клонируется/
обновляется, затем запускается официальный `install_and_autosync/install.ps1`.
Он сразу синхронизирует пользовательский `.cursor` и создаёт ежедневную задачу
Task Scheduler. Отдельный project-local wrapper больше не нужен.
