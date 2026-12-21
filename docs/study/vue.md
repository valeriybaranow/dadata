# Vue 3 с нуля. Справочник для адресного поиска

Vue связывает состояние приложения с HTML. Когда оператор вводит текст,
меняется значение переменной. Vue обновляет зависимую часть страницы.
Для первых примеров используем JavaScript и Composition API. Типы добавим
после знакомства с компонентами.

## Первый компонент

В проекте Vue с Vite файл AddressSearch.vue может выглядеть так.
Это учебный пример на локальных данных. Установка фронтенда запланирована на этап 4.

```vue
<script setup>
import { ref, computed } from 'vue'

const query = ref('')
const selected = ref(null)
const streets = [
  { id: 1, name: 'Казань, Ленина' },
  { id: 2, name: 'Самара, Ленина' },
  { id: 3, name: 'Самара, Полевая' }
]

const matches = computed(() => {
  const text = query.value.trim().toLowerCase()
  if (!text) return []
  return streets.filter(street => street.name.toLowerCase().includes(text))
})
</script>

<template>
  <label for="street">Город или улица</label>
  <input id="street" v-model="query" @input="selected = null">
  <p v-if="!query.trim()">Начните вводить адрес</p>
  <p v-else-if="matches.length === 0">Совпадений нет</p>
  <ul v-else>
    <li v-for="street in matches" :key="street.id">
      <button type="button" @click="selected = street">{{ street.name }}</button>
    </li>
  </ul>
  <p v-if="selected">Выбрано {{ selected.name }}</p>
</template>
```

## Шпаргалка

| Запись | Что происходит |
|---|---|
| `<script setup>` | Объявления доступны в шаблоне компонента |
| `<template>` | Описывает разметку страницы |
| `ref('')` | Создаёт реактивное значение с пустой строкой |
| `query.value` | В JavaScript читаем и меняем содержимое ref через value. В шаблоне для query достаточно имени |
| `v-model` | Связывает поле ввода с переменной в обе стороны |
| `computed` | Вычисляет производное значение и кеширует его до изменения реактивных зависимостей |
| `{{ ... }}` | Выводит значение как текст |
| `v-if`, `v-else-if`, `v-else` | Выбирают одну ветку разметки |
| `v-for`, `:key` | Повторяют элемент списка. Стабильный ID помогает Vue узнавать строку после сортировки |
| `:disabled="loading"` | Двоеточие связывает атрибут с выражением. Без него строка loading не вычисляется |
| `@click` | Вызывает действие при щелчке или активации кнопки клавиатурой |

**Пройди пример вручную.** Введи «лен», выбери Самару, затем допиши «х».
Сначала видны две улицы, после выбора появляется подпись, затем она исчезает
и появляется пустая выдача. Убери обработчик input и объясни оставшуюся подпись.

## Как разбить страницу на компоненты

Родитель хранит выбранный ID. Дочерняя кнопка получает улицу через props
и сообщает о выборе событием. В отдельном файле StreetButton.vue напиши:

```vue
<script setup>
const props = defineProps({ street: { type: Object, required: true } })
const emit = defineEmits(['choose'])
</script>

<template>
  <button type="button" @click="emit('choose', props.street.id)">
    {{ props.street.name }}
  </button>
</template>
```

В родителе импортируй StreetButton, объяви `const selectedId = ref(null)`
и внутри li замени кнопку на
`<StreetButton :street="street" @choose="selectedId = $event" />`.
Для подписи теперь ищи улицу по selectedId. При вводе сбрасывай selectedId.
Здесь $event содержит число, переданное через emit.

## Переход к API

Для фильтрации массива достаточно computed. Для побочного действия, например
сетевого запроса, используй watch. Следующий фрагмент заменяет локальный
computed при наличии метода CRM, возвращающего массив улиц. Добавь watch в импорт.

```js
const matches = ref([])
const loading = ref(false)
const error = ref('')

watch(query, (value, previous, onCleanup) => {
  const controller = new AbortController()
  const { signal } = controller
  matches.value = []
  error.value = ''
  loading.value = Boolean(value.trim())
  if (!loading.value) return

  const timer = setTimeout(async () => {
    try {
      const url = '/api/streets?q=' + encodeURIComponent(value.trim())
      const response = await fetch(url, { signal })
      if (!response.ok) throw new Error()
      const rows = await response.json()
      if (!signal.aborted) matches.value = rows
    } catch {
      if (!signal.aborted) error.value = 'Не удалось загрузить улицы'
    } finally {
      if (!signal.aborted) loading.value = false
    }
  }, 250)

  onCleanup(() => {
    clearTimeout(timer)
    controller.abort()
  })
})
```

Перед проверкой пустого массива добавь ветки v-else-if для loading и error.
Таймер ждёт паузу в наборе. При новом вводе Vue запускает очистку предыдущего
наблюдения. Проверка signal.aborted защищает даже индикатор загрузки от старого ответа.
Права на подсказки проверяет сервер CRM.

**Упражнение.** Добавь очистку поля по Escape через `@keydown.esc`.
Проверь пустой ввод, ошибку сети и две буквы подряд при медленном соединении.

[Реактивность](https://vuejs.org/guide/essentials/reactivity-fundamentals.html) ·
[Формы](https://vuejs.org/guide/essentials/forms.html) ·
[Компоненты](https://vuejs.org/guide/essentials/component-basics.html) ·
[Наблюдатели](https://vuejs.org/guide/essentials/watchers.html)
