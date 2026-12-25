# React с нуля. Поиск улицы в CRM

Цель первого занятия — показать две одноимённые улицы и дать оператору
выбрать нужный город. Введи «Ленина». Ожидаем две кнопки. Выбери Казань,
затем измени текст. Старый выбор должен исчезнуть.

## Первый компонент

Компонент — функция, которая описывает часть интерфейса. JSX позволяет
писать разметку внутри JavaScript. Фигурные скобки вставляют в неё значения.
Когда появится проект React с Vite, сохрани пример в `src/App.jsx` фронтенда.

```jsx
import { useState } from "react";

const streets = [
  { id: 1, name: "Москва, Ленина" },
  { id: 2, name: "Казань, Ленина" },
  { id: 3, name: "Самара, Полевая" },
];

function StreetButton({ street, onSelect }) {
  return (
    <button type="button" onClick={() => onSelect(street)}>
      {street.name}
    </button>
  );
}

export default function App() {
  const [query, setQuery] = useState("");
  const [selected, setSelected] = useState(null);
  const text = query.trim().toLowerCase();
  const matches = text
    ? streets.filter((street) => street.name.toLowerCase().includes(text))
    : [];

  function handleChange(event) {
    setQuery(event.target.value);
    setSelected(null);
  }

  return (
    <section>
      <label htmlFor="street">Город или улица</label>
      <input id="street" value={query} onChange={handleChange} />
      <p role="status">
        {!text
          ? "Начните вводить адрес"
          : matches.length
            ? ""
            : "Совпадений нет"}
      </p>
      <ul>
        {matches.map((street) => (
          <li key={street.id}>
            <StreetButton street={street} onSelect={setSelected} />
          </li>
        ))}
      </ul>
      {selected && <p>Выбрано — {selected.name}</p>}
    </section>
  );
}
```

## Как проследить ввод

1. `useState('')` задаёт начальное значение поля. В `query` хранится текст.
2. При вводе `onChange` вызывает `handleChange`. Функция передаёт новый текст
   в `setQuery` и сбрасывает выбранную улицу через `setSelected(null)`.
3. React снова вызывает компонент. Он вычисляет совпадения по текущему тексту.
4. `map` создаёт строки списка. По `key` React узнаёт каждую строку при изменениях.
5. Родитель передаёт в `StreetButton` данные и функцию выбора. При нажатии
   кнопка вызывает эту функцию и передаёт ей улицу.

## Переход к API CRM

Локальный массив годится для упражнения. В рабочем интерфейсе CRM проверяет
права на сервере. Браузер получает только доступные подсказки.

Следующий пример рассчитан на будущий маршрут `/api/streets`, который вернёт
массив улиц. Добавь `useEffect` в импорт. Внутри `App` замени вычисление
`matches` следующим фрагментом.

```jsx
const [matches, setMatches] = useState([]);
const [status, setStatus] = useState("idle");
const [retry, setRetry] = useState(0);

useEffect(() => {
  setMatches([]);
  if (!text) {
    setStatus("idle");
    return;
  }

  setStatus("loading");
  const controller = new AbortController();
  const { signal } = controller;
  const timer = setTimeout(async () => {
    try {
      const url = "/api/streets?q=" + encodeURIComponent(text);
      const response = await fetch(url, { signal });
      if (!response.ok) throw new Error();
      const rows = await response.json();
      if (signal.aborted) return;
      setMatches(rows);
      setStatus("ready");
    } catch {
      if (!signal.aborted) setStatus("error");
    }
  }, 300);

  return () => {
    clearTimeout(timer);
    controller.abort();
  };
}, [text, retry]);
```

При изменении текста React вызывает функцию очистки предыдущего эффекта.
Она снимает таймер и отменяет запрос. Проверка `signal.aborted` защищает
от записи запоздалого результата. Для повторной попытки замени абзац
с `role="status"` в первом примере следующей разметкой.

```jsx
<>
  <p role="status">
    {status === "idle" && "Начните вводить адрес"}
    {status === "loading" && "Ищем улицы…"}
    {status === "ready" && matches.length === 0 && "Совпадений нет"}
    {status === "error" && "Не удалось загрузить улицы"}
  </p>
  {status === "error" && (
    <button type="button" onClick={() => setRetry((n) => n + 1)}>
      Повторить
    </button>
  )}
</>
```

## Практика и самопроверка

Добавь ещё одну улицу Ленина в другом городе. Проверь выбор через Tab и Enter,
пустой ввод и запрос без совпадений. Для будущей проверки API задержи ответ
на «Лен» до получения ответа на «Полевая». В списке должна остаться Полевая.
Стрелки, Escape и проверка на телефоне входят в отдельный этап интерфейса.

Почему в первом примере список совпадений не хранится в состоянии?
Его можно вычислить из массива и текста. Отдельная копия потребует обновлять
два значения при каждом вводе. Во втором примере результат приходит с сервера,
поэтому его нужно сохранить до следующего ответа.

[Основы React](https://react.dev/learn) ·
[Поля ввода](https://react.dev/reference/react-dom/components/input) ·
[Эффекты и очистка](https://react.dev/reference/react/useEffect) ·
[Требования CRM](../product.md#интерфейс-на-react)
