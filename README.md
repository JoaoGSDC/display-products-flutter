# Display Products Flutter

A Flutter project for displaying products from FakeStoreAPI using Cubit architecture.

## Architecture

This project follows a clean architecture pattern with clear separation of concerns:

- **Data Layer**: Datasources and Repository implementations
- **Domain Layer**: Models and Repository interfaces
- **Presentation Layer**: Cubit (state management) and UI

## Features

- ✅ List products from FakeStoreAPI
- ✅ Display product image, title, price, and category
- ✅ Loading states
- ✅ Error handling with retry functionality
- ✅ Pull to refresh
- ✅ Clean architecture with Cubit + Repository pattern

## Getting Started

1. Install dependencies:
```bash
flutter pub get
```

2. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
 ├── data/
 │   ├── datasources/
 │   │   └── product_remote_datasource.dart
 │   └── repositories/
 │       └── product_repository_impl.dart
 ├── domain/
 │   ├── models/
 │   │   └── product.dart
 │   └── repositories/
 │       └── product_repository.dart
 ├── presentation/
 │   ├── cubit/
 │   │   ├── products_cubit.dart
 │   │   └── products_state.dart
 │   └── pages/
 │       └── products_page.dart
 └── main.dart
```

## Dependencies

- `flutter_bloc`: State management with Cubit
- `http`: HTTP client for API calls
- `equatable`: Value equality for models and states
