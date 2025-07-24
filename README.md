# Mini-POS Checkout Core

A headless, logic-only checkout engine for POS/ESS apps, built with BLoC, pure Dart, and fully unit-tested. No UI, no database, no plugins—just business logic, event/state modeling, and test discipline.

## Features
- Static product catalog loaded from asset
- Cart engine: add/remove/qty/discount, running totals (subtotal, VAT, grand total)
- Business rules: VAT 15%, lineNet, subtotal, etc.
- Receipt builder (pure function)
- Undo/redo last N cart actions
- Hydration: cart state survives restart
- 100% test coverage
- Money extension: `num.get asMoney ⇒ "12.34"`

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

## Skipped
- None

---
**How to use:**
- Import and use the BLoCs/models in your own app or tests.
- No UI included—logic only.
