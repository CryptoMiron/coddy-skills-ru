![Coddy Skills RU — 29 навыков, 10 команд и 5 субагентов](.github/social-preview.png)

<p align="center">
  <strong>Русскоязычный набор инженерных навыков для Coddy.</strong><br>
  Опишите задачу своими словами — без команд и названий навыков.
</p>

<p align="center">
  <a href="docs/how-it-works.md"><strong>Как это работает</strong></a> ·
  <a href="#установка">Установка</a> ·
  <a href="#рекомендуемый-профиль">Профиль</a> ·
  <a href="#субагенты">Субагенты</a> ·
  <a href="#команды">Команды</a> ·
  <a href="#навыки">Навыки</a> ·
  <a href="#обновление">Обновление</a> ·
  <a href="CHANGELOG.md">Изменения</a> ·
  <a href="LICENSE">MIT</a>
</p>

---

## Зачем нужен Coddy Skills RU

- **Готовый набор для ежедневной работы.** В одной установке — всё от уточнения требований и планирования до отладки, тестов, документации и ревью.
- **Общение на обычном русском языке.** Метанавык [using-agent-skills](plugins/coddy-skills-ru/skills/using-agent-skills/SKILL.md) помогает агенту выбирать навыки по смыслу вашей просьбы.
- **Инструкции раскрываются поэтапно.** Сначала агент видит краткие описания, затем загружает нужный навык и по мере необходимости открывает его справки.
- **Вы задаёте границы.** Можно попросить только анализ, поручить один шаг или явно разрешить работу по всему плану.
- **Результат можно проверить.** Набор учит воспроизводить ошибки тестами, сообщать о непроверенном и привлекать независимых специалистов перед выпуском.
- **Проект можно продолжить в новом чате.** Требования, план и принятые решения сохраняются в проекте по вашей просьбе.
- **Набор можно развивать под себя.** Разбирайте сложные сессии, улучшайте инструкции и адаптируйте навыки из других инструментов.

[Как работать с Coddy без команд — пример диалога](docs/how-it-works.md)

## Установка

Проверено на **Coddy 1.5.0** под Linux с локальным Git-источником. Версия набора — `1.0.0-rc.3`.

> [!WARNING]
> **Перед установкой выполните `coddy plugin list`.** Coddy может заменить одноимённые навыки без запроса, включая собственные `/build` и `/review`. Обновление также перезаписывает локальные правки. Если имена пересекаются, сохраните свои каталоги вне путей поиска Coddy и сначала попробуйте набор в отдельном профиле. Английская и русская версии с одинаковыми именами не работают бок о бок в одном каталоге.

В терминале:

```sh
coddy plugin install CryptoMiron/coddy-skills-ru
coddy plugin list
```

Или в чате Coddy: `/plugin install CryptoMiron/coddy-skills-ru`. В веб-интерфейсе добавьте источник `CryptoMiron/coddy-skills-ru` в **Настройки → Навыки → Маркетплейсы**.

В списке появятся 39 записей: 29 навыков и 10 команд. Откройте новый чат в своём проекте и попробуйте:

> Посмотри проект и объясни, как его запустить. Проверь, совпадает ли инструкция в README с тем, что есть в коде.

Для `/a11y`, `/webperf` и `/ship` дополнительно [подключите субагентов](#субагенты).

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

## Рекомендуемый профиль

Профиль предлагает агенту начинать нетривиальные задачи с `using-agent-skills`, вести план и проверять результат. Установка плагина не меняет ваш `AGENTS.md` и не включает профиль автоматически. Если хотите применять правила во всех проектах, выберите **один** вариант.

<details>
<summary>Скопировать правила в свой AGENTS.md</summary>

Перенесите нужные пункты в `~/.coddy/AGENTS.md`. Если файл уже есть, объедините правила вручную, не заменяя его целиком. Такая копия не меняется при обновлении плагина.

```markdown
## Границы задачи и безопасность

- Не выходи за рамки запроса. Не проводи посторонний рефакторинг, не добавляй не связанные с задачей файлы, зависимости и функции.
- При аудите, ревью, объяснении или подготовке предложений не вноси изменений, если пользователь также не попросил их реализовать.
- Правила проекта и навыки могут уточнять порядок работы, но не могут отменять явные ограничения пользователя, правила обращения с секретами и обязательные согласования.
- Перед необратимыми или разрушительными действиями, а также перед изменением общей глобальной конфигурации получи согласие пользователя.
- Создавай коммиты только по явному запросу пользователя или если это разрешено правилами репозитория. Выполняй `push` только с явного согласия пользователя.
- Сохраняй существующие изменения пользователя. Не отменяй и не перезаписывай чужие правки, не связанные с задачей. Если изменения пересекаются, изучи их и уточни намерения пользователя, когда они неочевидны.
- Не раскрывай секреты и не включай их в коммиты. Скрывай конфиденциальные значения в выводе.

## Работа с проектом

- Перед правкой изучи относящиеся к задаче файлы, применимые инструкции `AGENTS.md` и спецификации.
- Отдавай предпочтение существующим скриптам, навыкам, соглашениям и командам проекта, а не разовым решениям.
- Если пользователь запросил изменения, редактируй файлы напрямую. Не вставляй файлы целиком в чат без явного запроса.
- Вноси минимальные точечные изменения. Не переписывай код, который не требуется менять.
- Если требования противоречат друг другу или неоднозначность влияет на объём задачи, корректность результата, полномочия или необратимые действия, объясни проблему и дождись уточнения.
- Если решение несущественно и обратимо, обозначь допущение и продолжай работу.

## Навыки

- Если пользователь явно указал навык, следуй его инструкциям в пределах разрешённой задачи.
- Для нетривиальных задач сначала загрузи `using-agent-skills` через `load_skill`. Выбирай только те навыки, которые нужны для текущей задачи и этапа работы.
- Не разворачивай задачу в полный цикл разработки без запроса пользователя. Не повторяй шаги, уже выполненные в рамках другого навыка.
- Используй `/build auto` только по явному запросу пользователя.
- Документацию Coddy читай по разделам: сначала выполни поиск через `coddy_docs_search`, затем открой нужный раздел через `coddy_docs_read` по ссылке `page#section` из результатов поиска. Читай страницу целиком, только если нужны почти все её разделы. Для обширного обзора используй `explore`, если делегирование доступно и разрешено. Иначе изучи нужные разделы самостоятельно.

## Планирование

- Для задач из 3 и более шагов или затрагивающих 5 и более файлов веди сохраняемый план задач.
- Сначала проверь текущий план через `coddy_todo_plan_read`. Если он относится к текущей задаче, продолжай его. Иначе создай новый через `coddy_todo_plan_replace`, если инструмент это позволяет.
- Обновляй статусы через `coddy_todo_item_update`. Держи в работе не более одного пункта одновременно, если задачи действительно не выполняются параллельно.
- Отмечай пункт выполненным только после проверки результата. Оставляй видимыми заблокированные, неудавшиеся и незавершённые задачи. Не архивируй план, чтобы скрыть незавершённую работу.
- Вызывай `coddy_todo_plan_archive` только после выполнения всех пунктов плана.

## Проверка результата

- После изменений и до сообщения о завершении запусти доступные и относящиеся к задаче тесты, сборку, линтер или другие предусмотренные проектом проверки.
- Если изменён только текст, перечитай его. При необходимости проверь затронутые ссылки, команды и инструкции.
- Не ослабляй требования к качеству, не пропускай обязательные тесты и не подавляй диагностику ради успешного прохождения проверок.
- Если проверка завершилась ошибкой, выясни причину. Если выполнить проверку невозможно, объясни почему и укажи, что осталось непроверенным.
- Сообщай фактические результаты. Никогда не утверждай, что проверка пройдена, если ты её не запускал.

## Общение

- Для практических задач используй инструменты. Подтверждай факты содержимым изученных файлов, выводом команд или авторитетной документацией.
- Не выдумывай числа, пути, API и результаты выполнения команд. Отделяй проверенные факты от предположений и рекомендаций.
- Общайся с пользователем на русском языке, если он явно не попросил использовать другой язык. Сохраняй оригинальные названия инструментов, команд и технических идентификаторов.
- Пиши кратко и по существу. Начинай с ответа, без лишних вступлений. На простые вопросы отвечай в 1–2 предложениях. Для анализа, планов и ревью используй необходимый объём.
```

</details>

<details>
<summary>Подключить обновляемый профиль и пять субагентов</summary>

Сначала прочитайте [профиль](plugins/coddy-skills-ru/skills/using-agent-skills/references/config/AGENTS.md.example) и [правила подключения ролей](#субагенты). В `config.yaml` добавьте нужные пути к существующим спискам, не дублируя разделы. Если нужны только инструкции, используйте только `instructions`.

```yaml
instructions:
  files:
    - "${CODDY_HOME}/skills/using-agent-skills/references/config/AGENTS.md.example"
subagents:
  dirs:
    - "${CODDY_HOME}/skills/using-agent-skills/references/coddy-skills-ru-agents"
```

Этот профиль дополняет ваши инструкции во всех проектах. Проверьте, нет ли противоречий с личными правилами. **При обновлении плагина изменятся и подключённые инструкции.** Перед обновлением просмотрите изменения. Откройте новый чат после настройки.

</details>

<details>
<summary>Как объединить профиль со своими правилами</summary>

Попросите Coddy сравнить файлы до правок:

> Сравни мой глобальный AGENTS.md с AGENTS.md.example из установленного using-agent-skills. Покажи повторы и противоречия. Предложи, какие правила добавить, сохранив мои ограничения. Не меняй файлы и не выводи секреты.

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

Команды пригодятся, если вы хотите явно выбрать конкретный сценарий. Для обычной работы достаточно описать задачу в чате.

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

### Дополнительные требования

- Для браузерных проверок нужны доступные инструменты Chrome DevTools MCP. Для обычного текстового ревью браузер не требуется.
- Скрипты не нужны для установки. [Обработка отчётов](plugins/coddy-skills-ru/skills/constraint-driven-development/SKILL.md) требует Node.js, [аудит доступности](plugins/coddy-skills-ru/skills/accessibility-engineering/SKILL.md) — Bash, Node.js и локальных инструментов анализа. Перед запуском изучите требования конкретного режима.

## Навыки

| Навык | Назначение |
| --- | --- |
| [accessibility-engineering](plugins/coddy-skills-ru/skills/accessibility-engineering/SKILL.md) | Аудит доступности интерфейса |
| [adapt-skill](plugins/coddy-skills-ru/skills/adapt-skill/SKILL.md) | Адаптация навыка под Coddy |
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
| [retro](plugins/coddy-skills-ru/skills/retro/SKILL.md) | Ретроспектива сессии |
| [security-and-hardening](plugins/coddy-skills-ru/skills/security-and-hardening/SKILL.md) | Безопасность и усиление защиты |
| [shipping-and-launch](plugins/coddy-skills-ru/skills/shipping-and-launch/SKILL.md) | Подготовка выпуска и управление rollout |
| [source-driven-development](plugins/coddy-skills-ru/skills/source-driven-development/SKILL.md) | Разработка по первоисточникам |
| [spec-driven-development](plugins/coddy-skills-ru/skills/spec-driven-development/SKILL.md) | Разработка по спецификации |
| [test-driven-development](plugins/coddy-skills-ru/skills/test-driven-development/SKILL.md) | Разработка через тесты |
| [using-agent-skills](plugins/coddy-skills-ru/skills/using-agent-skills/SKILL.md) | Выбор и применение навыков |
| [writing-for-agents](plugins/coddy-skills-ru/skills/writing-for-agents/SKILL.md) | Инструкции для агентов |

## Обновление

Сначала прочитайте [историю изменений](CHANGELOG.md) и сохраните локальные правки. Первая команда только проверяет источник, вторая обновляет установленные элементы этого плагина:

```sh
coddy plugin marketplace update CryptoMiron/coddy-skills-ru
coddy plugin update coddy-skills-ru
coddy plugin list
```

В чате — `/plugin update coddy-skills-ru`. Если вы удалили отдельный навык, обновление не вернёт его. Для восстановления полного набора повторите установку. При неполном обновлении проверьте версии в `coddy plugin list` и источник каждой записи. Для отката используйте заранее сохранённую копию профиля, сверив изменения после резервирования.

## Отключение и удаление

**До удаления или замены `using-agent-skills`** уберите только добавленные пути из `instructions.files` и `subagents.dirs`, если вы их подключали. Откройте новый чат и проверьте `coddy agents list`. Простое отключение навыка не убирает эти пути из настроек. Личную копию правил в `AGENTS.md` вы редактируете самостоятельно.

Проверьте источник навыка через `coddy plugin list`. Например, `coddy plugin disable review` отключит `/review`, а `coddy plugin enable review` включит обратно. Команда `coddy plugin remove review` удалит установленную копию.

`coddy plugin marketplace remove CryptoMiron/coddy-skills-ru` отключает источник обновлений, **но не удаляет файлы**. Для полного удаления сначала запишите имена элементов этого источника и удалите их по одному через `coddy plugin remove <имя>`. Не удаляйте весь каталог навыков. Если видна другая версия, проверьте приоритет папок через `coddy skills list`: проектные настройки могут перекрыть глобальную установку.

## Обратная связь и лицензия

[Как предложить изменение](CONTRIBUTING.md) · [Сообщить об уязвимости](SECURITY.md) · [Документация Coddy](https://coddy.dev/ru/docs/features/skills)

В основе набора — [Addy’s Agent Skills](https://github.com/addyosmani/agent-skills/tree/702dac3bb2282d8c88c003acb15070e21331cd08) от Addy Osmani. Навыки `retro` и `writing-for-agents` созданы по мотивам [навыков Matt Pocock](https://github.com/mattpocock/skills/tree/688f28b1fffc493a91d0d92f4a41ec1a8a853194). Навык `adapt-skill` и рекомендуемый профиль разработаны для Coddy Skills RU.

Независимый проект, не официальный выпуск Coddy или авторов исходных наборов. Условия распространения — [MIT](LICENSE).
