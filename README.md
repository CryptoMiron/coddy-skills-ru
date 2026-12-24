![Coddy Skills RU — 26 навыков, 10 команд и 5 субагентов](https://repository-images.githubusercontent.com/1510412048/9abc517a-a812-44b7-80ed-8e11f51e8bd0)

<p align="center">
  <strong>Русскоязычный набор инженерных навыков для Coddy.</strong><br>
  От уточнения задачи и спецификации до тестов, ревью и выпуска.
</p>

<p align="center">
  <a href="docs/how-it-works.md"><strong>Как это работает</strong></a> ·
  <a href="#установка">Установка</a> ·
  <a href="#субагенты">Субагенты</a> ·
  <a href="#команды">Команды</a> ·
  <a href="#навыки">Навыки</a> ·
  <a href="#обновление">Обновление</a> ·
  <a href="CHANGELOG.md">Изменения</a> ·
  <a href="LICENSE">MIT</a>
</p>

---

## Зачем нужен Coddy Skills RU

Вы просите добавить экспорт заказов в CSV. На экране 20 строк, а под фильтр подходят 350. Сколько строк должно попасть в файл? Оба варианта можно реализовать без ошибок — и один из них окажется не тем, что вы хотели.

**Набор связывает требования, реализацию и проверку.** Вы согласуете поведение до написания кода, а затем можете проследить, в какой задаче оно реализовано и каким тестом подтверждено.

- **Вы задаёте темп.** Можно остановиться на спецификации, поручить одну задачу или пройти согласованный план целиком.
- **Работу проще продолжить в другом чате.** Требования, план и решения можно сохранить в проекте, а статус задач — в одном списке или трекере.
- **Видно, что проверено.** Инструкции требуют отличать пройденный тест от проверки, которую не удалось запустить.

[Как это работает: от первого вопроса до выпуска на примере экспорта в CSV →](docs/how-it-works.md)

## Установка

Проверено на **Coddy 1.5.0** под Linux с локальным Git-источником. Версия набора — `1.0.0-rc.2`.

> [!WARNING]
> **Перед установкой выполните `coddy plugin list`.** Coddy может заменить одноимённые навыки без запроса, включая собственные `/build` и `/review`. Обновление также перезаписывает локальные правки. Если имена пересекаются, сохраните свои каталоги вне путей поиска Coddy и сначала попробуйте набор в отдельном профиле. Английская и русская версии с одинаковыми именами не работают бок о бок в одном каталоге.

В терминале:

```sh
coddy plugin install CryptoMiron/coddy-skills-ru
coddy plugin list
```

Или в чате Coddy: `/plugin install CryptoMiron/coddy-skills-ru`. В веб-интерфейсе добавьте источник `CryptoMiron/coddy-skills-ru` в **Настройки → Навыки → Маркетплейсы**.

В списке появятся 36 записей с версией и источником. Для `/a11y`, `/webperf` и `/ship` дополнительно [подключите субагентов](#субагенты). Остальные команды можно попробовать сразу в новом чате:

```text
/spec Опиши экспорт заказов в CSV. Уточни требования к кодировке и правам доступа. Код пока не пиши.
```

<details>
<summary>Сначала проверить установку в отдельном профиле (Linux/macOS)</summary>

Выполните в терминале вне рабочего проекта. Команды создают временный каталог и выводят его путь. Для запуска Coddy в этом профиле потребуется отдельная настройка доступа к модели.

```sh
(
  profile=$(mktemp -d) || exit 1
  printf 'Тестовый профиль: %s\n' "$profile"
  cd "$profile" || exit 1
  unset CODDY_CONFIG CODDY_CWD
  export HOME="$profile" CODDY_HOME="$profile/.coddy"
  coddy plugin install CryptoMiron/coddy-skills-ru && coddy plugin list
)
```

Переменные действуют только внутри скобок. После проверки можно удалить созданный временный каталог. Отдельный профиль разделяет файлы конфигурации, но не ограничивает права самого процесса.

</details>

## Субагенты

Пять определений поставляются вместе с навыком `using-agent-skills`. Coddy 1.5.0 не активирует их при установке плагина. Копировать файлы вручную не нужно.

| Команда | Кто проверяет |
| --- | --- |
| `/a11y` | [accessibility-auditor](plugins/coddy-skills-ru/skills/using-agent-skills/references/coddy-skills-ru-agents/accessibility-auditor.md) — доступность по WCAG 2.2 AA |
| `/webperf` | [web-performance-auditor](plugins/coddy-skills-ru/skills/using-agent-skills/references/coddy-skills-ru-agents/web-performance-auditor.md) — производительность веб-интерфейса |
| `/ship` | [code-reviewer](plugins/coddy-skills-ru/skills/using-agent-skills/references/coddy-skills-ru-agents/code-reviewer.md), [security-auditor](plugins/coddy-skills-ru/skills/using-agent-skills/references/coddy-skills-ru-agents/security-auditor.md) и [test-engineer](plugins/coddy-skills-ru/skills/using-agent-skills/references/coddy-skills-ru-agents/test-engineer.md) — независимые заключения по коду, безопасности и покрытию |

**Перед подключением** выполните `coddy agents list` в нужном проекте и просмотрите определения по ссылкам. Если уже есть совместимые роли, можно оставить их. Дополнительный каталог имеет приоритет над стандартными, включая проектные: одноимённые файлы сохранятся, но Coddy будет выбирать другие определения. Из нескольких дополнительных каталогов побеждает последний.

В **Настройки → Субагенты** добавьте в `subagents.dirs` один путь:

```text
${CODDY_HOME}/skills/using-agent-skills/references/coddy-skills-ru-agents
```

Или укажите его в `config.yaml`. Если раздел уже существует, добавьте только элемент списка, не заменяя остальные настройки:

```yaml
subagents:
  dirs:
    - "${CODDY_HOME}/skills/using-agent-skills/references/coddy-skills-ru-agents"
```

Сохраните настройки и снова выполните `coddy agents list`. Проверьте все пять имён, столбцы `PATH` и `TRUST`. Нужен доступ к `spawn_agent`, а для `/ship` — три свободных параллельных запуска. Если определение требует одобрения, сначала проверьте путь и содержимое. [Настройка и доверие в Coddy](https://coddy.dev/ru/docs/features/subagents).

Ролям доступны только чтение и поиск. Они не меняют файлы, не запускают тесты, браузер или других агентов. Для Deep передайте готовые отчёты или результаты разрешённых измерений основной сессии. По одному URL или исходному коду измерения не подтверждаются.

> [!IMPORTANT]
> Вне рабочей папки Coddy считает каталог пользовательским и доверяет определениям без отдельного одобрения. Подключайте только указанный подкаталог, а не весь `references/`. Изменения ролей и их прав вступают в силу вместе с обновлением `using-agent-skills`. Проверяйте их перед обновлением, особенно при смене источника навыка.

## Команды

| Команда | Когда использовать |
| --- | --- |
| [/spec](plugins/coddy-skills-ru/skills/spec/SKILL.md) | Зафиксировать требования и границы задачи до реализации |
| [/plan-tasks](plugins/coddy-skills-ru/skills/plan-tasks/SKILL.md) | Разбить спецификацию на проверяемые задачи. `/plan` зарезервирована Coddy |
| [/build](plugins/coddy-skills-ru/skills/build/SKILL.md) | Выполнить следующую задачу плана с проверками и отдельным коммитом при наличии полномочий |
| [/test](plugins/coddy-skills-ru/skills/test/SKILL.md) | Воспроизвести ошибку тестом или реализовать поведение через TDD |
| [/review](plugins/coddy-skills-ru/skills/review/SKILL.md) | Проверить корректность, читаемость, архитектуру, безопасность и производительность |
| [/code-simplify](plugins/coddy-skills-ru/skills/code-simplify/SKILL.md) | Упростить код, сохранив поведение |
| [/constraints](plugins/coddy-skills-ru/skills/constraints/SKILL.md) | Согласовать и проверять требования к качеству |
| [/a11y](plugins/coddy-skills-ru/skills/a11y/SKILL.md) | Заказать аудит доступности у субагента |
| [/webperf](plugins/coddy-skills-ru/skills/webperf/SKILL.md) | Заказать анализ веб-производительности у субагента |
| [/ship](plugins/coddy-skills-ru/skills/ship/SKILL.md) | Получить три независимых заключения и решение о готовности, без выкладки |

Например, после согласования спецификации вызовите `/plan-tasks`, затем согласуйте план. `/build` по умолчанию берёт одну задачу. Для ревью достаточно `/review Проверь незакоммиченные изменения, ничего не исправляй`. Не нужно запускать всю цепочку для каждого вопроса.

### Дополнительные требования

- Для браузерных проверок нужны доступные инструменты Chrome DevTools MCP. Для обычного текстового ревью браузер не требуется.
- Скрипты не нужны для установки. [Обработка отчётов](plugins/coddy-skills-ru/skills/constraint-driven-development/SKILL.md) требует Node.js, [аудит доступности](plugins/coddy-skills-ru/skills/accessibility-engineering/SKILL.md) — Bash, Node.js и локальных инструментов анализа. Перед запуском изучите требования конкретного режима.

## Навыки

| Навык | Назначение |
| --- | --- |
| [accessibility-engineering](plugins/coddy-skills-ru/skills/accessibility-engineering/SKILL.md) | Аудит доступности интерфейса |
| [api-and-interface-design](plugins/coddy-skills-ru/skills/api-and-interface-design/SKILL.md) | Проектирование API и интерфейсов |
| [browser-testing-with-devtools](plugins/coddy-skills-ru/skills/browser-testing-with-devtools/SKILL.md) | Проверка веб-интерфейса в браузере |
| [ci-cd-and-automation](plugins/coddy-skills-ru/skills/ci-cd-and-automation/SKILL.md) | CI/CD и автоматизация проверок |
| [code-review-and-quality](plugins/coddy-skills-ru/skills/code-review-and-quality/SKILL.md) | Ревью кода и качества изменений |
| [code-simplification](plugins/coddy-skills-ru/skills/code-simplification/SKILL.md) | Упрощение кода |
| [constraint-driven-development](plugins/coddy-skills-ru/skills/constraint-driven-development/SKILL.md) | Проверяемые требования к качеству |
| [context-engineering](plugins/coddy-skills-ru/skills/context-engineering/SKILL.md) | Управление контекстом агента |
| [debugging-and-error-recovery](plugins/coddy-skills-ru/skills/debugging-and-error-recovery/SKILL.md) | Диагностика ошибок и восстановление работы |
| [deprecation-and-migration](plugins/coddy-skills-ru/skills/deprecation-and-migration/SKILL.md) | Вывод из эксплуатации и миграция |
| [documentation-and-adrs](plugins/coddy-skills-ru/skills/documentation-and-adrs/SKILL.md) | Документация и архитектурные решения |
| [doubt-driven-development](plugins/coddy-skills-ru/skills/doubt-driven-development/SKILL.md) | Независимая проверка решений |
| [frontend-ui-engineering](plugins/coddy-skills-ru/skills/frontend-ui-engineering/SKILL.md) | Разработка пользовательского интерфейса |
| [git-workflow-and-versioning](plugins/coddy-skills-ru/skills/git-workflow-and-versioning/SKILL.md) | Работа с Git и версиями |
| [idea-refine](plugins/coddy-skills-ru/skills/idea-refine/SKILL.md) | Проработка идеи |
| [incremental-implementation](plugins/coddy-skills-ru/skills/incremental-implementation/SKILL.md) | Реализация небольшими завершёнными шагами |
| [interview-me](plugins/coddy-skills-ru/skills/interview-me/SKILL.md) | Уточнение требований через интервью |
| [observability-and-instrumentation](plugins/coddy-skills-ru/skills/observability-and-instrumentation/SKILL.md) | Наблюдаемость и инструментирование |
| [performance-optimization](plugins/coddy-skills-ru/skills/performance-optimization/SKILL.md) | Оптимизация производительности |
| [planning-and-task-breakdown](plugins/coddy-skills-ru/skills/planning-and-task-breakdown/SKILL.md) | Планирование и декомпозиция задач |
| [security-and-hardening](plugins/coddy-skills-ru/skills/security-and-hardening/SKILL.md) | Безопасность и усиление защиты |
| [shipping-and-launch](plugins/coddy-skills-ru/skills/shipping-and-launch/SKILL.md) | Подготовка выпуска и управление rollout |
| [source-driven-development](plugins/coddy-skills-ru/skills/source-driven-development/SKILL.md) | Разработка по первоисточникам |
| [spec-driven-development](plugins/coddy-skills-ru/skills/spec-driven-development/SKILL.md) | Разработка по спецификации |
| [test-driven-development](plugins/coddy-skills-ru/skills/test-driven-development/SKILL.md) | Разработка через тесты |
| [using-agent-skills](plugins/coddy-skills-ru/skills/using-agent-skills/SKILL.md) | Выбор и применение навыков |

## Обновление

Сначала прочитайте [историю изменений](CHANGELOG.md) и сохраните локальные правки. Первая команда только проверяет источник, вторая обновляет установленные элементы этого плагина:

```sh
coddy plugin marketplace update CryptoMiron/coddy-skills-ru
coddy plugin update coddy-skills-ru
coddy plugin list
```

В чате — `/plugin update coddy-skills-ru`. Если вы удалили отдельный навык, обновление не вернёт его. Для восстановления полного набора повторите установку. При неполном обновлении проверьте версии в `coddy plugin list` и источник каждой записи. Для отката используйте заранее сохранённую копию профиля, сверив изменения после резервирования.

## Отключение и удаление

Чтобы отключить роли, удалите только добавленный путь из `subagents.dirs` и проверьте `coddy agents list`. Сделайте это **до удаления или замены `using-agent-skills`**, чтобы будущий владелец этого пути не поставлял вам роли. Отключение навыка не удаляет каталог определений из настроек.

Проверьте источник навыка через `coddy plugin list`. Например, `coddy plugin disable review` отключит `/review`, а `coddy plugin enable review` включит обратно. Команда `coddy plugin remove review` удалит установленную копию.

`coddy plugin marketplace remove CryptoMiron/coddy-skills-ru` отключает источник обновлений, **но не удаляет файлы**. Для полного удаления сначала запишите имена элементов этого источника и удалите их по одному через `coddy plugin remove <имя>`. Не удаляйте весь каталог навыков. Если видна другая версия, проверьте приоритет папок через `coddy skills list`: проектные настройки могут перекрыть глобальную установку.

## Обратная связь и лицензия

[Как предложить изменение](CONTRIBUTING.md) · [Сообщить об уязвимости](SECURITY.md) · [Документация Coddy](https://coddy.dev/ru/docs/features/skills)

Независимый проект на основе [Addy’s Agent Skills](https://github.com/addyosmani/agent-skills/tree/702dac3bb2282d8c88c003acb15070e21331cd08) от Addy Osmani. Тексты и рабочие процессы переработаны для Coddy и русскоязычной аудитории. Это не официальный выпуск Coddy или Addy Osmani. Условия распространения — [MIT](LICENSE).
