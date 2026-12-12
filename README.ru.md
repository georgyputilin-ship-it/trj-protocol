# trj-protocol

**Task · Report · Journal — минимальный файловый протокол и Stop-хук для связи чата (Claude, Antigravity) и терминальных AI-агентов с экономией токенов.**

> [English version (README.md)](./README.md)

`trj-protocol` — это не очередной тяжёлый фреймворк. Это один компактный **строительный блок управления проектами** (3 Markdown-файла + 2 shell-хука), который связывает **чат-планировщик** и **терминальных агентов** в единый прозрачный трек без лишнего расхода контекста.

---

## Какую пользу даёт `trj-protocol`

Когда вы планируете в чате (Antigravity, Claude), а код пишут агенты в терминале (Claude Code, Cursor, Codex), возникают две проблемы:
1. **Перерасход токенов:** приходится пересказывать контекст терминалу или скармливать чату огромные логи и диффы.
2. **Потеря трека проекта:** терминальный агент закрывает сессию без внятного отчёта, а через пару дней уже непонятно, что и почему менялось.

**`trj-protocol` решает обе задачи:**
- **Экономия токенов в чате:** планировщик ставит короткий `TASK_NNN.md` и читает только `REPORT_NNN.md` + хвост `JOURNAL.md`, без лишнего шума.
- **Экономия токенов в терминале:** на `SessionStart` агент автоматически получает только **последние 15 строк** `JOURNAL.md` и конкретный `TASK_NNN.md`.
- **Жёсткий `Stop`-хук (`exit 2`):** если агент изменил файлы в git, но не дописал итог в `JOURNAL.md`, хук не даёт ему завершить сессию.
- **Чистый git:** через `.trj/link` папку `_TRJ/` можно вынести за пределы репозитория (в Drive, iCloud, Obsidian) — её видят и чат, и терминальные агенты, а `git log` не засоряется.

---

## Как устроен цикл

```mermaid
flowchart LR
    C["Чат-планировщик (Antigravity / Claude)"] -->|"1. Пишет TASK_NNN.md"| T["Терминальный агент (CLI / IDE)"]
    T -->|"2. Правит код и гоняет тесты"| R["3. Пишет REPORT_NNN.md"]
    R -->|"4. Дописывает 2–3 строки"| J["JOURNAL.md (только дописывается)"]
    J -->|"5. Хвост грузится на SessionStart"| C
```

| Файл | Назначение | Правило |
|---|---|---|
| `TASK_<NNN>_<тема>.md` | Цель, шаги, критерии приёмки, ограничения | Пишет планировщик до старта работы |
| `REPORT_<NNN>_<тема>.md` | Изменённые файлы, вывод тестов, способ отката | Пишет агент; только факты и команды |
| `JOURNAL.md` | Хронология проекта (только дописывается) | Не стирается; хвост подгружается на `SessionStart` |

---

## Быстрый старт за 30 секунд

### 1. Склонируйте `trj-protocol`
```bash
git clone https://github.com/georgyputilin-ship-it/trj-protocol.git ~/code/trj-protocol
```

### 2. Инициализируйте `_TRJ/` в проекте
Локально в репозитории:
```bash
cd /path/to/your-project
bash ~/code/trj-protocol/init.sh --lang ru
```
Или во внешней папке (Obsidian / Drive / Notes):
```bash
bash ~/code/trj-protocol/init.sh --lang ru --link ~/Notes/your-project
```

### 3. Подключите адаптер из [`adapters/`](./adapters)
- **Antigravity:** [`adapters/SKILL.md`](./adapters/SKILL.md)
- **Claude Code:** [`adapters/CLAUDE.md`](./adapters/CLAUDE.md)
- **Cursor / Codex:** [`adapters/AGENTS.md`](./adapters/AGENTS.md)

### 4. Включите хуки `SessionStart` и `Stop` (Claude Code)
Добавьте [`hooks/settings.json.example`](./hooks/settings.json.example) в `.claude/settings.local.json` и укажите пути к `~/code/trj-protocol/hooks/`.

---

## Пример

Полный цикл одной задачи — в [`examples/001-auth-timeout/`](./examples/001-auth-timeout) (`TASK_001` → `REPORT_001` → `JOURNAL.md`).

---

## Лицензия

[MIT](./LICENSE)
