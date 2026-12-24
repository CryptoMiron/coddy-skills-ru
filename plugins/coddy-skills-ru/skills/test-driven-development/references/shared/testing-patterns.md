# Приёмы тестирования: примеры на JavaScript/TypeScript

Краткая справка к навыку `test-driven-development`. Примеры на JavaScript/TypeScript с Jest, React Testing Library, Supertest и Playwright показывают применение общих принципов тестирования.

**Для любого стека:** используй структуру Arrange-Act-Assert, содержательные имена тестов, подменяй зависимости только на границах системы и избегай перечисленных антипаттернов.

**Для конкретного проекта:** используй его тестовый фреймворк, команды запуска и соглашения. В другом стеке переноси смысл проверок, а не синтаксис JS/TS; например, в проекте на Python с `unittest` или `pytest` применяй принятые в репозитории инструменты и стиль проверок.

Примеры не требуют установки показанных библиотек, смены тестового фреймворка или добавления всех показанных видов тестов. Выбирай проверку по поведению, которое нужно подтвердить.

## Содержание

- [Структура теста (Arrange-Act-Assert)](#структура-теста-arrange-act-assert)
- [Имена тестов](#имена-тестов)
- [Распространённые проверки](#распространённые-проверки)
- [Подмена зависимостей](#подмена-зависимостей)
- [Тестирование компонентов React](#тестирование-компонентов-react)
- [Интеграционные тесты API](#интеграционные-тесты-api)
- [Сквозные тесты (Playwright)](#сквозные-тесты-playwright)
- [Антипаттерны тестирования](#антипаттерны-тестирования)

## Структура теста (Arrange-Act-Assert)

Разделяй тест на три смысловые части:

1. **Arrange — подготовка:** задай входные данные и исходные условия.
2. **Act — действие:** выполни проверяемую операцию.
3. **Assert — проверка:** сопоставь наблюдаемый результат с ожидаемым.

Пример на JS/TS с Jest:

```typescript
it('creates a task with expected fields and default status', () => {
  // Arrange: prepare input
  const input = { title: 'Test Task', priority: 'high' };

  // Act: perform the operation
  const result = createTask(input);

  // Assert: verify the outcome
  expect(result.title).toBe('Test Task');
  expect(result.priority).toBe('high');
  expect(result.status).toBe('pending');
});
```

## Имена тестов

Имя должно описывать ожидаемое поведение и условие, чтобы по падению было понятно, какое требование нарушено. Следуй принятому в проекте формату имён.

Ориентир: **[что проверяем] [ожидаемое поведение] [при каком условии]**. Часть описания можно вынести в имя группы тестов.

Пример имён на JS/TS с Jest. Пустые тела показывают только структуру имён, а не готовые тесты:

```typescript
describe('TaskService.createTask', () => {
  it('creates a task with default pending status', () => {});
  it('throws ValidationError when title is empty', () => {});
  it('trims whitespace from title', () => {});
  it('generates a unique ID for each task', () => {});
});
```

## Распространённые проверки

Проверяй конкретные свойства результата, существенные для контракта. Если ожидается определённое значение или ошибка, одной проверки существования результата или факта ошибки недостаточно.

Ниже приведены независимые примеры проверок Jest для JS/TS, а не последовательность действий одного теста:

```typescript
// Equality
expect(result).toBe(expected);           // Object.is
expect(result).toEqual(expected);        // deep equality (objects/arrays)
expect(result).toStrictEqual(expected);  // deep equality + type matching

// Truthiness
expect(result).toBeTruthy();
expect(result).toBeFalsy();
expect(result).toBeNull();
expect(result).toBeDefined();
expect(result).toBeUndefined();

// Numbers
expect(result).toBeGreaterThan(5);
expect(result).toBeLessThanOrEqual(10);
expect(result).toBeCloseTo(0.3, 5);      // floating point

// Strings
expect(result).toMatch(/pattern/);
expect(result).toContain('substring');

// Arrays / objects
expect(array).toContain(item);
expect(array).toHaveLength(3);
expect(object).toHaveProperty('key', 'value');

// Errors
expect(() => fn()).toThrow();
expect(() => fn()).toThrow(ValidationError);
expect(() => fn()).toThrow('specific message');

// Async
await expect(asyncFn()).resolves.toBe(value);
await expect(asyncFn()).rejects.toThrow(Error);
```

Для асинхронной операции дождись результата проверки средствами своего фреймворка; не допускай, чтобы ошибка осталась незамеченной.

## Подмена зависимостей

Предпочитай реальную реализацию. Если она слишком медленная, недетерминированная или вызывает неподконтрольные побочные эффекты, используй простейшую подходящую подмену:

1. **Реальная реализация** — обычно даёт наибольшую уверенность в поведении.
2. **Fake** — упрощённая рабочая реализация зависимости, например база данных в памяти.
3. **Stub** — заранее заданный ответ без значимого поведения.
4. **Mock** — проверка вызовов и взаимодействий; применяй экономно.

Проверяй результат операции, а не последовательность внутренних вызовов. Проверка взаимодействия уместна, когда само взаимодействие на границе входит в проверяемый контракт.

### Подмена функций

Примеры API Jest для JS/TS. Варианты настройки и проверки показаны независимо друг от друга:

```typescript
const mockFn = jest.fn();

// Configuration examples
mockFn.mockReturnValue(42);
mockFn.mockResolvedValue({ data: 'test' });
mockFn.mockImplementation((x) => x * 2);

// Assertion examples after the operation under test
expect(mockFn).toHaveBeenCalled();
expect(mockFn).toHaveBeenCalledWith('arg1', 'arg2');
expect(mockFn).toHaveBeenCalledTimes(3);
```

### Подмена модулей

Примеры на JS/TS с Jest:

```typescript
// Mock an entire module
jest.mock('./database', () => ({
  query: jest.fn().mockResolvedValue([{ id: 1, title: 'Test' }]),
}));

// Mock a non-deterministic ID source while keeping other exports
jest.mock('./utils', () => ({
  ...jest.requireActual('./utils'),
  generateId: jest.fn().mockReturnValue('test-id'),
}));
```

### Подменяй только на границах системы

| Допустимые места подмены при необходимости | Что не следует подменять |
|---|---|
| Обращения к базе данных | Внутренние вспомогательные функции |
| HTTP-запросы | Бизнес-логику |
| Операции с файловой системой | Преобразования данных |
| Вызовы внешних API | Функции валидации |
| Источник времени или даты | Чистые функции |

Не подменяй границу, если проверяешь поведение самой границы. Искусственно вызванное исключение не доказывает устойчивость к завершению процесса, а проверка вызова метода транзакции не доказывает, что база данных действительно откатила изменения.

## Тестирование компонентов React

Проверяй наблюдаемое пользователем поведение компонента. Предпочитай поиск элементов по доступной роли и имени или связанной подписи, а не по тестовым идентификаторам, если это соответствует инструментам проекта.

Пример на JS/TS с React Testing Library и Jest:

```tsx
import { render, screen, fireEvent, waitFor } from '@testing-library/react';

describe('TaskForm', () => {
  it('submits the form with entered data', async () => {
    const onSubmit = jest.fn();
    render(<TaskForm onSubmit={onSubmit} />);

    // Find elements by accessible role and name
    await screen.findByRole('textbox', { name: /title/i });
    fireEvent.change(screen.getByRole('textbox', { name: /title/i }), {
      target: { value: 'New Task' },
    });
    fireEvent.click(screen.getByRole('button', { name: /create/i }));

    await waitFor(() => {
      expect(onSubmit).toHaveBeenCalledWith({ title: 'New Task' });
    });
  });

  it('shows a validation error for an empty title', async () => {
    render(<TaskForm onSubmit={jest.fn()} />);

    fireEvent.click(screen.getByRole('button', { name: /create/i }));

    expect(await screen.findByText(/title is required/i)).toBeInTheDocument();
  });
});
```

Здесь `onSubmit` — публичный способ передачи результата из компонента, а не проверка скрытой внутренней последовательности вызовов. Пример предполагает, что в проекте настроены используемые расширения проверок, включая `toBeInTheDocument()`.

## Интеграционные тесты API

Проверяй контракт API на границе приложения: входные данные, статус ответа, существенные поля результата и ожидаемые ошибки.

Пример на JS/TS с Supertest и Jest. Маршрут, статусы ответов, структура данных и `testToken` относятся к примеру; в своём проекте используй его собственный контракт и тестовые данные:

```typescript
import request from 'supertest';
import { app } from '../src/app';

describe('POST /api/tasks', () => {
  it('creates a task and returns 201', async () => {
    const response = await request(app)
      .post('/api/tasks')
      .send({ title: 'Test Task' })
      .set('Authorization', `Bearer ${testToken}`)
      .expect(201);

    expect(response.body).toMatchObject({
      id: expect.any(String),
      title: 'Test Task',
      status: 'pending',
    });
  });

  it('returns 422 for invalid input', async () => {
    const response = await request(app)
      .post('/api/tasks')
      .send({ title: '' })
      .set('Authorization', `Bearer ${testToken}`)
      .expect(422);

    expect(response.body.error.code).toBe('VALIDATION_ERROR');
  });

  it('returns 401 without authentication', async () => {
    await request(app)
      .post('/api/tasks')
      .send({ title: 'Test' })
      .expect(401);
  });
});
```

## Сквозные тесты (Playwright)

Используй сквозной тест для критического пользовательского сценария, который важно проверить целиком. Подтверди наблюдаемый результат каждого существенного этапа.

Пример на JS/TS с Playwright: вход, создание задачи и отметка о выполнении. Учётные данные вымышлены; пример предназначен для тестового окружения:

```typescript
import { test, expect } from '@playwright/test';

test('user can create and complete a task', async ({ page }) => {
  await page.goto('/');
  await page.getByRole('textbox', { name: /email/i }).fill('test@example.com');
  await page.getByLabel(/password/i).fill('testpass123');
  await page.getByRole('button', { name: /log in/i }).click();

  await page.getByRole('button', { name: /new task/i }).click();
  await page.getByRole('textbox', { name: /title/i }).fill('Buy groceries');
  await page.getByRole('button', { name: /create/i }).click();

  // The list item has no accessible name from its content alone.
  const task = page.getByRole('listitem').filter({ hasText: /buy groceries/i });
  await expect(task).toBeVisible();

  await task.getByRole('checkbox', { name: /complete buy groceries/i }).check();
  await expect(task).toHaveCSS('text-decoration-line', 'line-through');
});
```

Зачёркивание в этом примере — ожидаемый визуальный результат. Не переноси конкретный CSS-признак в проект, где завершение обозначается иначе.

## Антипаттерны тестирования

| Антипаттерн | Проблема | Что делать вместо этого |
|---|---|---|
| Проверять детали реализации | Тест ломается при рефакторинге без изменения поведения | Проверяй входы, выходы и наблюдаемые эффекты |
| Сохранять снимки всего подряд | Изменения больших снимков перестают проверять | Проверяй конкретные значения; используй снимки избирательно и проверяй каждое изменение |
| Использовать общее изменяемое состояние | Тесты влияют друг на друга и зависят от порядка запуска | Подготавливай и очищай состояние для каждого теста |
| Проверять сторонний код вместо своего | Тест подтверждает поведение библиотеки, а не приложения | Проверяй собственный контракт; при необходимости подменяй стороннюю зависимость на границе |
| Пропускать тесты ради успешного CI | Реальные дефекты остаются незамеченными | Устрани причину падения; не отключай и не удаляй проверку ради успешного CI |
| Оставлять `test.skip` навсегда | Неработающая проверка превращается в мёртвый код | Восстанови тест; действительно устаревший тест удаляй только в пределах задачи и правил проекта, не теряя требуемого покрытия |
| Использовать слишком общие проверки | Регрессии остаются незамеченными | Проверяй конкретное ожидаемое значение, ошибку или эффект |
| Не дожидаться асинхронных проверок | Ошибки теряются, тест ложно проходит | Дожидайся завершения операции и проверки; в асинхронных примерах JS/TS используй `await` |
