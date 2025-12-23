# Документация проекта "Мобильная Клиника"

## Оглавление
1. [Общее описание](#общее-описание)
2. [Архитектура приложения](#архитектура-приложения)
3. [Технологический стек](#технологический-стек)
4. [Структура проекта](#структура-проекта)
5. [Модели данных](#модели-данных)
6. [Сервисы](#сервисы)
7. [Экраны приложения](#экраны-приложения)
8. [Работа с базой данных](#работа-с-базой-данных)
9. [Потоки данных](#потоки-данных)
10. [Ключевые алгоритмы](#ключевые-алгоритмы)

---

## Общее описание

**Мобильная Клиника** - это Flutter приложение для управления медицинскими записями, рецептами и диагнозами. Приложение поддерживает две роли пользователей: **пациент** и **врач**.

### Основной функционал:
- Регистрация и авторизация пользователей
- Запись на приём к врачу
- Просмотр записей на приём
- Выдача рецептов (для врачей)
- Постановка диагнозов (для врачей)
- Просмотр рецептов и диагнозов (для пациентов)
- Управление профилем

---

## Архитектура приложения

Приложение построено по **многослойной архитектуре** (Layered Architecture):

```
┌─────────────────────────────────────┐
│         Presentation Layer          │
│         (Screens/UI)                │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│         Business Logic Layer         │
│         (Services)                   │
└──────────────┬──────────────────────┘
               │
┌──────────────▼──────────────────────┐
│         Data Layer                    │
│         (Models/Hive)                │
└───────────────────────────────────────┘
```

### Слои:

1. **Presentation Layer (Слой представления)**
   - Экраны (Screens) - UI компоненты
   - Виджеты для отображения данных
   - Навигация между экранами

2. **Business Logic Layer (Слой бизнес-логики)**
   - AuthService - управление авторизацией
   - HiveService - работа с базой данных

3. **Data Layer (Слой данных)**
   - Модели данных (Models)
   - Hive база данных
   - Адаптеры для сериализации

---

## Технологический стек

### Основные технологии:
- **Flutter 3.0+** - кроссплатформенный фреймворк
- **Dart 3.0+** - язык программирования

### Зависимости:

#### База данных:
- **hive: ^2.2.3** - NoSQL база данных для локального хранения
- **hive_flutter: ^1.1.0** - интеграция Hive с Flutter
- **hive_generator: ^2.0.1** - генератор адаптеров (dev)

#### UI и локализация:
- **flutter_localizations** - поддержка локализации
- **intl: ^0.20.2** - форматирование дат и чисел
- **google_fonts: ^6.1.0** - шрифты

#### Утилиты:
- **uuid: ^4.2.1** - генерация уникальных идентификаторов
- **shared_preferences: ^2.2.2** - хранение настроек и сессии
- **path_provider: ^2.1.1** - получение путей к файловой системе

---

## Структура проекта

```
lib/
├── main.dart                          # Точка входа приложения
├── models/                            # Модели данных
│   ├── user_model.dart               # Модель пользователя
│   ├── doctor_model.dart             # Модель врача
│   ├── appointment_model.dart        # Модель записи на приём
│   ├── prescription_model.dart        # Модель рецепта
│   ├── diagnosis_model.dart          # Модель диагноза
│   └── *.g.dart                      # Сгенерированные адаптеры Hive
├── screens/                           # Экраны приложения
│   ├── splash_screen.dart            # Экран загрузки
│   ├── auth/                         # Авторизация
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home/                         # Главный экран
│   │   └── home_screen.dart
│   ├── appointments/                 # Записи на приём
│   │   ├── appointments_screen.dart
│   │   ├── book_appointment_screen.dart
│   │   └── appointment_detail_screen.dart
│   ├── prescriptions/                # Рецепты
│   │   ├── prescriptions_screen.dart
│   │   └── create_prescription_screen.dart
│   ├── diagnoses/                    # Диагнозы
│   │   ├── diagnoses_screen.dart
│   │   └── create_diagnosis_screen.dart
│   └── profile/                      # Профиль
│       └── profile_screen.dart
└── services/                         # Сервисы
    ├── auth_service.dart             # Сервис авторизации
    └── hive_service.dart             # Сервис работы с БД
```

---

## Модели данных

### UserModel (Модель пользователя)

**Расположение:** `lib/models/user_model.dart`

**Назначение:** Хранит информацию о пользователе (пациенте или враче)

**Поля:**
- `id: String` - уникальный идентификатор
- `name: String` - ФИО пользователя
- `email: String` - email адрес
- `password: String` - пароль (в реальном приложении должен быть захеширован)
- `phone: String` - номер телефона
- `role: String` - роль ('patient' или 'doctor')
- `createdAt: DateTime` - дата создания аккаунта

**Hive настройки:**
- `@HiveType(typeId: 0)` - тип для Hive
- Все поля помечены `@HiveField` для сериализации

**Использование:**
- Хранится в `HiveService.userBox`
- Используется для авторизации и идентификации пользователя

---

### DoctorModel (Модель врача)

**Расположение:** `lib/models/doctor_model.dart`

**Назначение:** Расширенная информация о враче

**Поля:**
- `id: String` - уникальный идентификатор профиля врача
- `userId: String` - ссылка на UserModel
- `specialization: String` - специализация
- `experience: String` - опыт работы
- `description: String` - описание
- `imageUrl: String` - URL фотографии
- `workingHours: List<String>` - рабочие часы по дням недели

**Связь с UserModel:**
- Один UserModel с role='doctor' может иметь один DoctorModel
- Связь через `userId`

**Использование:**
- Отображается при выборе врача для записи
- Хранится в `HiveService.doctorBox`

---

### AppointmentModel (Модель записи на приём)

**Расположение:** `lib/models/appointment_model.dart`

**Назначение:** Запись пациента на приём к врачу

**Поля:**
- `id: String` - уникальный идентификатор
- `patientId: String` - ID пациента
- `doctorId: String` - ID врача (userId врача)
- `dateTime: DateTime` - дата и время приёма
- `status: String` - статус ('scheduled', 'completed', 'cancelled')
- `notes: String?` - дополнительные заметки

**Жизненный цикл:**
1. Создаётся со статусом 'scheduled'
2. После приёма врач может изменить статус на 'completed'
3. Может быть отменён (статус 'cancelled')

**Использование:**
- Хранится в `HiveService.appointmentBox`
- Фильтруется по `patientId` или `doctorId`

---

### PrescriptionModel (Модель рецепта)

**Расположение:** `lib/models/prescription_model.dart`

**Назначение:** Рецепт, выписанный врачом пациенту

**Поля:**
- `id: String` - уникальный идентификатор
- `patientId: String` - ID пациента
- `doctorId: String` - ID врача
- `appointmentId: String` - ID записи, к которой относится рецепт
- `date: DateTime` - дата выписки
- `medications: List<MedicationItem>` - список лекарств
- `instructions: String?` - инструкции по приёму

**MedicationItem (Вложенная модель):**
- `name: String` - название лекарства
- `dosage: String` - дозировка
- `frequency: String` - частота приёма
- `duration: int` - длительность в днях

**Использование:**
- Создаётся врачом после приёма
- Просматривается пациентом
- Хранится в `HiveService.prescriptionBox`

---

### DiagnosisModel (Модель диагноза)

**Расположение:** `lib/models/diagnosis_model.dart`

**Назначение:** Диагноз, поставленный врачом

**Поля:**
- `id: String` - уникальный идентификатор
- `patientId: String` - ID пациента
- `doctorId: String` - ID врача
- `appointmentId: String` - ID записи
- `date: DateTime` - дата постановки диагноза
- `diagnosis: String` - диагноз
- `symptoms: String?` - симптомы
- `recommendations: String?` - рекомендации

**Использование:**
- Создаётся врачом после приёма
- Просматривается пациентом
- Хранится в `HiveService.diagnosisBox`

---

## Сервисы

### HiveService

**Расположение:** `lib/services/hive_service.dart`

**Назначение:** Централизованный сервис для работы с базой данных Hive

#### Инициализация:

```dart
static Future<void> init() async
```

**Что делает:**
1. Открывает все необходимые Box'ы (таблицы):
   - `userBox` - пользователи
   - `doctorBox` - врачи
   - `appointmentBox` - записи
   - `prescriptionBox` - рецепты
   - `diagnosisBox` - диагнозы
2. Создаёт тестовые данные при первом запуске

#### Методы работы с пользователями:

**getUserByEmail(String email)**
- Поиск пользователя по email
- Возвращает `UserModel?` или `null`

**login(String email, String password)**
- Проверяет email и пароль
- Возвращает `UserModel?` при успешной авторизации

**register({...})**
- Создаёт нового пользователя
- Генерирует уникальный ID через UUID
- Сохраняет в `userBox`

#### Методы работы с врачами:

**getAllDoctors()**
- Возвращает список всех врачей
- Используется для выбора врача при записи

**getDoctorByUserId(String userId)**
- Находит профиль врача по ID пользователя

#### Методы работы с записями:

**createAppointment({...})**
- Создаёт новую запись
- Статус по умолчанию: 'scheduled'
- Сохраняет в `appointmentBox`

**getAppointmentsByPatient(String patientId)**
- Получает все записи пациента
- Сортирует по дате (новые сначала)

**getAppointmentsByDoctor(String doctorId)**
- Получает все записи врача
- Сортирует по дате

#### Методы работы с рецептами:

**createPrescription({...})**
- Создаёт рецепт с списком лекарств
- Связывает с записью через `appointmentId`

**getPrescriptionsByPatient(String patientId)**
- Получает все рецепты пациента
- Сортирует по дате

#### Методы работы с диагнозами:

**createDiagnosis({...})**
- Создаёт диагноз
- Связывает с записью через `appointmentId`

**getDiagnosesByPatient(String patientId)**
- Получает все диагнозы пациента
- Сортирует по дате

---

### AuthService

**Расположение:** `lib/services/auth_service.dart`

**Назначение:** Управление сессией пользователя

#### Принцип работы:

Использует комбинацию:
- **Hive** - для хранения данных пользователей
- **SharedPreferences** - для хранения состояния сессии

#### Методы:

**login(String email, String password)**
1. Вызывает `HiveService.login()` для проверки данных
2. При успехе сохраняет в SharedPreferences:
   - `is_logged_in: true`
   - `user_id: <id пользователя>`
3. Возвращает `bool` (успех/неудача)

**register({...})**
1. Проверяет, не существует ли пользователь с таким email
2. Создаёт пользователя через `HiveService.register()`
3. Сохраняет сессию в SharedPreferences
4. Возвращает `bool`

**logout()**
1. Удаляет данные сессии из SharedPreferences
2. Перенаправляет на экран входа

**isLoggedIn()**
- Проверяет наличие активной сессии
- Возвращает `bool`

**getCurrentUser()**
1. Получает `user_id` из SharedPreferences
2. Загружает `UserModel` из Hive по ID
3. Возвращает `UserModel?`

---

## Экраны приложения

### SplashScreen

**Расположение:** `lib/screens/splash_screen.dart`

**Назначение:** Экран загрузки при запуске приложения

**Логика работы:**
1. Отображается 2 секунды
2. Проверяет наличие активной сессии через `AuthService.isLoggedIn()`
3. Перенаправляет:
   - Если сессия активна → `HomeScreen`
   - Если нет → `LoginScreen`

---

### LoginScreen / RegisterScreen

**Расположение:** `lib/screens/auth/`

**Назначение:** Авторизация и регистрация

**LoginScreen:**
- Форма входа (email, пароль)
- Валидация полей
- Вызов `AuthService.login()`
- При успехе → переход на `HomeScreen`

**RegisterScreen:**
- Форма регистрации (ФИО, email, телефон, пароль, роль)
- Выбор роли (пациент/врач)
- Валидация всех полей
- Вызов `AuthService.register()`
- Проверка на существующего пользователя

---

### HomeScreen

**Расположение:** `lib/screens/home/home_screen.dart`

**Назначение:** Главный экран с навигацией

**Структура:**
- Использует `NavigationBar` для навигации
- Разные вкладки для пациентов и врачей

**Для пациентов:**
1. Главная (быстрые действия)
2. Записи
3. Рецепты
4. Диагнозы
5. Профиль

**Для врачей:**
1. Главная
2. Записи
3. Профиль

**Логика:**
- Загружает текущего пользователя через `AuthService.getCurrentUser()`
- Определяет роль и показывает соответствующие вкладки

---

### BookAppointmentScreen

**Расположение:** `lib/screens/appointments/book_appointment_screen.dart`

**Назначение:** Запись на приём

**Процесс:**
1. Выбор врача из списка (RadioListTile)
2. Выбор даты (DatePicker)
3. Выбор времени (TimePicker)
4. Опциональные заметки
5. Создание записи через `HiveService.createAppointment()`

**Валидация:**
- Все обязательные поля должны быть заполнены
- Дата не может быть в прошлом

---

### AppointmentsScreen

**Расположение:** `lib/screens/appointments/appointments_screen.dart`

**Назначение:** Список записей

**Для пациентов:**
- Показывает записи пациента
- Фильтрация через `HiveService.getAppointmentsByPatient()`

**Для врачей:**
- Показывает записи врача
- Фильтрация через `HiveService.getAppointmentsByDoctor()`

**Отображение:**
- Карточки с информацией о записи
- Статус (цветная метка)
- Дата и время
- Заметки (если есть)
- Нажатие открывает детали записи

---

### AppointmentDetailScreen

**Расположение:** `lib/screens/appointments/appointment_detail_screen.dart`

**Назначение:** Детали записи

**Для пациентов:**
- Просмотр информации о враче
- Дата, время, статус
- Заметки

**Для врачей:**
- Просмотр информации о пациенте
- Кнопки действий:
  - Выписать рецепт → `CreatePrescriptionScreen`
  - Поставить диагноз → `CreateDiagnosisScreen`
  - Завершить приём (изменяет статус на 'completed')

---

### CreatePrescriptionScreen

**Расположение:** `lib/screens/prescriptions/create_prescription_screen.dart`

**Назначение:** Создание рецепта

**Процесс:**
1. Отображает информацию о пациенте
2. Добавление лекарств через диалог:
   - Название
   - Дозировка
   - Частота
   - Длительность
3. Опциональные инструкции
4. Сохранение через `HiveService.createPrescription()`

**Валидация:**
- Должно быть хотя бы одно лекарство
- Все поля лекарства обязательны

---

### PrescriptionsScreen

**Расположение:** `lib/screens/prescriptions/prescriptions_screen.dart`

**Назначение:** Список рецептов пациента

**Отображение:**
- ExpansionTile для каждого рецепта
- При раскрытии показывает:
  - Список лекарств (карточки)
  - Инструкции (если есть)
- Сортировка по дате (новые сначала)

---

### CreateDiagnosisScreen

**Расположение:** `lib/screens/diagnoses/create_diagnosis_screen.dart`

**Назначение:** Создание диагноза

**Процесс:**
1. Отображает информацию о пациенте
2. Обязательное поле: диагноз
3. Опциональные: симптомы, рекомендации
4. Сохранение через `HiveService.createDiagnosis()`

---

### DiagnosesScreen

**Расположение:** `lib/screens/diagnoses/diagnoses_screen.dart`

**Назначение:** Список диагнозов пациента

**Отображение:**
- ExpansionTile для каждого диагноза
- При раскрытии показывает:
  - Диагноз (выделен)
  - Симптомы (если есть)
  - Рекомендации (если есть)

---

### ProfileScreen

**Расположение:** `lib/screens/profile/profile_screen.dart`

**Назначение:** Профиль пользователя

**Отображение:**
- Аватар (иконка)
- ФИО
- Роль (бейдж)
- Email
- Телефон
- Кнопка выхода

**Выход:**
- Вызывает `AuthService.logout()`
- Перенаправляет на `LoginScreen`

---

## Работа с базой данных

### Hive - NoSQL база данных

**Почему Hive:**
- Быстрая работа с локальными данными
- Простая интеграция с Flutter
- Типобезопасность через адаптеры
- Не требует сервера

### Инициализация в main.dart:

```dart
await Hive.initFlutter();
```

Инициализирует Hive для Flutter, создаёт директорию для хранения данных.

### Регистрация адаптеров:

```dart
Hive.registerAdapter(UserModelAdapter());
Hive.registerAdapter(DoctorModelAdapter());
// ... и т.д.
```

Адаптеры генерируются автоматически через `build_runner` на основе аннотаций `@HiveType` и `@HiveField`.

### Структура хранения:

Hive использует **Box'ы** (аналог таблиц в SQL):

- `users` - все пользователи
- `doctors` - профили врачей
- `appointments` - записи на приём
- `prescriptions` - рецепты
- `diagnoses` - диагнозы

### Операции:

**Запись:**
```dart
await box.put(key, value);
```

**Чтение:**
```dart
final value = box.get(key);
```

**Получение всех значений:**
```dart
final all = box.values.toList();
```

**Фильтрация:**
```dart
final filtered = box.values.where((item) => item.field == value).toList();
```

---

## Потоки данных

### Поток авторизации:

```
LoginScreen
    ↓ (ввод данных)
AuthService.login()
    ↓ (проверка)
HiveService.login()
    ↓ (поиск в userBox)
UserModel?
    ↓ (если найден)
SharedPreferences (сохранение сессии)
    ↓
HomeScreen
```

### Поток создания записи:

```
BookAppointmentScreen
    ↓ (выбор врача, даты, времени)
HiveService.createAppointment()
    ↓ (создание AppointmentModel)
appointmentBox.put()
    ↓
AppointmentsScreen (обновление списка)
```

### Поток работы врача с приёмом:

```
AppointmentDetailScreen
    ↓ (врач выбирает действие)
CreatePrescriptionScreen / CreateDiagnosisScreen
    ↓ (заполнение данных)
HiveService.createPrescription() / createDiagnosis()
    ↓ (сохранение)
prescriptionBox / diagnosisBox
    ↓
Обновление статуса записи на 'completed'
```

### Поток просмотра данных пациентом:

```
PrescriptionsScreen / DiagnosesScreen
    ↓ (загрузка)
HiveService.getPrescriptionsByPatient() / getDiagnosesByPatient()
    ↓ (фильтрация по patientId)
prescriptionBox / diagnosisBox.values.where(...)
    ↓ (сортировка)
Отображение в UI
```

---

## Ключевые алгоритмы

### 1. Генерация уникальных ID

**Где:** `HiveService`, все методы создания

**Как работает:**
```dart
static const uuid = Uuid();
final id = uuid.v4();
```

Использует библиотеку `uuid` для генерации UUID v4 (случайный уникальный идентификатор).

### 2. Фильтрация и сортировка записей

**Где:** `HiveService.getAppointmentsByPatient()`

**Алгоритм:**
```dart
return appointmentBox.values
    .where((apt) => apt.patientId == patientId)
    .toList()
  ..sort((a, b) => b.dateTime.compareTo(a.dateTime));
```

1. Получает все значения из Box
2. Фильтрует по `patientId`
3. Сортирует по дате (новые сначала)

### 3. Проверка существования пользователя

**Где:** `HiveService.getUserByEmail()`

**Алгоритм:**
```dart
for (var user in userBox.values) {
  if (user.email == email) {
    return user;
  }
}
return null;
```

Линейный поиск по всем пользователям. В реальном приложении лучше использовать индексацию.

### 4. Инициализация тестовых данных

**Где:** `HiveService._createInitialData()`

**Алгоритм:**
1. Проверяет, пуста ли `userBox`
2. Если пуста - создаёт двух тестовых врачей
3. Создаёт для них профили в `doctorBox`

**Зачем:** Для демонстрации работы приложения без необходимости регистрации врачей.

### 5. Управление сессией

**Где:** `AuthService`

**Алгоритм:**
1. При входе сохраняет `user_id` в SharedPreferences
2. При каждом запросе текущего пользователя:
   - Читает `user_id` из SharedPreferences
   - Загружает `UserModel` из Hive по ID
3. При выходе очищает SharedPreferences

**Преимущества:**
- Быстрый доступ к текущему пользователю
- Не нужно хранить пароль в памяти
- Простая реализация

---

## Вопросы для защиты

### 1. Почему выбрана архитектура с сервисами?

**Ответ:** 
- Разделение ответственности (Separation of Concerns)
- Легче тестировать бизнес-логику отдельно от UI
- Возможность переиспользования логики
- Упрощение поддержки кода

### 2. Почему Hive, а не SQLite?

**Ответ:**
- Hive быстрее для простых операций
- Не требует SQL запросов
- Типобезопасность через адаптеры
- Проще интеграция с Flutter
- Для данного приложения достаточно NoSQL структуры

### 3. Как обеспечивается безопасность данных?

**Ответ:**
- Пароли хранятся в открытом виде (для демо)
- В реальном приложении нужно хеширование (bcrypt)
- Данные хранятся локально на устройстве
- Для продакшена нужен сервер с шифрованием

### 4. Как масштабировать приложение?

**Ответ:**
- Добавить серверную часть (REST API)
- Мигрировать на Firebase или другую облачную БД
- Добавить кэширование
- Оптимизировать запросы (индексы)
- Добавить пагинацию для больших списков

### 5. Как работает навигация?

**Ответ:**
- Используется `Navigator` из Flutter
- `MaterialPageRoute` для переходов
- `NavigationBar` для нижней навигации
- Состояние навигации управляется через `StatefulWidget`

### 6. Как обрабатываются ошибки?

**Ответ:**
- Валидация форм на клиенте
- Проверка существования пользователя при регистрации
- `SnackBar` для отображения ошибок пользователю
- В реальном приложении нужен более детальный error handling

---

## Заключение

Приложение "Мобильная Клиника" демонстрирует:
- Работу с локальной базой данных Hive
- Многослойную архитектуру
- Разделение ролей пользователей
- Полный цикл работы с медицинскими данными

Все компоненты спроектированы для легкого расширения и поддержки.





