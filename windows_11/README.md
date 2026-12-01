# Windows 11 setup

Безопасные точки входа:

- `setup_system.bat` — полный setup;
- `download_desired_apps.bat` — установка приложений;
- `update_desired_apps.bat` — обновление приложений;
- `apply_settings_to_desired_apps.bat` — языки и файловые ассоциации.

Все основные entrypoints поддерживают `--dry-run`, `--verbose`; setup/apply также поддерживают `--no-reboot`. `download`, `update` и `setup` поддерживают `--group minimal|full`. По умолчанию выбирается `full`.

Throne устанавливается как обычное приложение, но его профиль/TUN не переключаются автоматически: сценарий выполняет только безопасную capability detection и предупреждает о ручном шаге, если надёжная поддержка не обнаружена.

Удаление приложений выполняется только через `delete_desired_apps.bat` по явному действию пользователя и не запускается тестами.

Интеграция GitHub/ai_workflow: `src/link_ai_workflow_cursor.ps1`.
