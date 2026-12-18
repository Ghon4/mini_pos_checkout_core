# Mini-POS Checkout Core

![tests](https://github.com/Ghon4/mini_pos_checkout_core/actions/workflows/tests.yml/badge.svg)
A headless, logic-only checkout engine for POS/ESS apps, built with BLoC, pure Dart, and fully unit-tested. No database, no plugins—just business logic, event/state modeling, and test discipline.

## Features
- Static product catalog loaded from asset
- Cart engine: add/remove/qty/discount, running totals (subtotal, VAT, grand total)
- Business rules: VAT 15%, lineNet, subtotal, etc.
- Receipt builder (pure function)
- Undo/redo last N cart actions
- Hydration: cart state survives restart
- 100% test coverage
- Money extension: `num.get asMoney ⇒ "12.34"`
- **Minimal demo UI** (see `lib/presentation/ui/mini_pos_home_page.dart`):
  - Catalog and cart views
  - Add/remove/change qty/discount
  - Totals and checkout receipt
  - Responsive layout (mobile/tablet/desktop)

> **Note:** The UI is for demonstration only. All business logic is fully testable and headless as required by the task.

## Folder Structure
```
lib/
  src/
    catalog/
      item.dart
      catalog_bloc.dart
    cart/
      models.dart
      cart_bloc.dart
      receipt.dart
    util/
      money_extension.dart
  presentation/
    ui/
      mini_pos_home_page.dart
assets/
  catalog.json
```

## Requirements
- Flutter 3.19+
- Dart 3.3+

## Setup & Testing
```sh
flutter pub get
flutter test --coverage
```
- Coverage report: `coverage/lcov.info`

## Time Spent
- ~2.5 hours (all must-have and nice-to-have items completed)

## Finished
- [x] CatalogBloc (loads from asset)
- [x] CartBloc (all events, value equality)
- [x] Business rules (VAT, subtotal, etc.)
- [x] Receipt builder
- [x] 3+ unit tests
- [x] Hidden-test ready (all public)
- [x] Code quality (analyze clean)
- [x] Undo/redo
- [x] Hydration
- [x] 100% coverage
- [x] Money extension
- [x] **Minimal demo UI** (optional, for demonstration)

## Skipped
- None

---
**How to use:**
- Import and use the BLoCs/models in your own app or tests.
- Run the demo UI with `flutter run` (optional).
