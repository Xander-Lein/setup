# Smoke tests

| Script | Purpose |
|--------|---------|
| `Invoke-SetupHostSmoke.ps1` | Pester + all `*.bat --dry-run` |

```powershell
powershell -ExecutionPolicy Bypass -File src\smoke\Invoke-SetupHostSmoke.ps1
```
