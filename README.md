# TO_DO_LIST

A modern To-Do List app built with Flutter, Hive for local storage, and TableCalendar for calendar-based task management.

## Features

- Add, edit, and delete tasks
- Assign priority (Low, Medium, High) and category (Work, Personal, Study) to each task
- Calendar view to organize tasks by date
- Mark tasks as completed
- Light and dark theme support
- Persistent local storage using Hive (no internet required)

## Getting Started

1. **Clone the repository:**
	```powershell
	git clone https://github.com/Ahmad-Contribution/TO_DO_LIST.git
	```
2. **Install dependencies:**
	```powershell
	flutter pub get
	```
3. **Run the app:**
	```powershell
	flutter run
	```

## Project Structure

- `lib/models/task.dart`: Task model with Hive adapters
- `lib/pages/home_page.dart`: Main page with calendar and task list
- `lib/pages/task_form_page.dart`: Add/edit task form
- `lib/utils/app_theme.dart`: Light/dark theme definitions
- `lib/main.dart`: App entry point

## Dependencies

- [Flutter](https://flutter.dev/)
- [Hive](https://docs.hivedb.dev/)
- [Hive Flutter](https://docs.hivedb.dev/#/hive_flutter/)
- [TableCalendar](https://pub.dev/packages/table_calendar)
- [Intl](https://pub.dev/packages/intl)

## Customization

- You can easily add more categories or priorities in `task.dart`.
- The UI uses Material 3 and is fully themeable via `app_theme.dart`.

## License

This project is open source and available under the MIT License.
