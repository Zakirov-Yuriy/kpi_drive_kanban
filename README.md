# 📌 KPI-Drive Kanban & Table Board

Тестовое задание (Frontend, Flutter) для компании **KPI-Drive**.  
Проект реализует **Kanban-доску** и **Таблицы задач** с возможностью drag & drop
(перемещение задач внутри папки и между папками).

---

## 🚀 Возможности

- Авторизация по Bearer Token.
- Загрузка задач с backend (REST API).
- **Kanban board**:
  - Задачи в колонках (по `parent_id`).
  - Поддержка drag & drop внутри и между колонками.
- **Таблицы**:
  - Список папок слева, список задач по выбранной папке в центре.
  - Перенос задач:
    - внутри папки (изменение порядка),
    - между папками (drop на папку в левой панели).
  - Текст задачи всегда отображается полностью (многострочный).
- Детальная панель задачи справа.
- Тёмная тема по умолчанию, переключатель темы (light/dark).

---

## 🛠️ Технологии

- **Flutter 3.x**
- **Riverpod** — управление состоянием
- **drag_and_drop_lists** — drag & drop для Kanban
- **ReorderableListView + Draggable/DragTarget** — drag & drop для таблиц
- **Material 3 / ThemeData** — оформление

---

## 🔧 Запуск

1. Установите зависимости:
   ```bash
   flutter pub get
   ```

2. Запустите приложение (например, в Chrome):
   ```bash
   flutter run -d chrome
   ```

---

## 📸 Скриншоты

### Kanban Board
![Kanban Screenshot](screenshots/kanban.png)

### Table Board
![Table Screenshot](screenshots/table.png)

---

## 📹 Демонстрация

Короткое видео работы проекта: [https://drive.google.com/file/d/1M1-ACacvDeeNfB-OTHC5IDnGqIm3QCU6/view?usp=sharing]

---

## 📄 Резюме

Резюме доступно по ссылке: [https://hh.ru/applicant/resumes](https://hh.ru)
