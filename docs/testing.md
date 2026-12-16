# Testing

The project uses several test layers and keeps the feature catalogue under test, so documentation cannot drift from the code.

## Layers

| Layer | What it checks | Command |
|---|---|---|
| Unit | Use cases, repositories, money arithmetic, licence verification and data-access queries | `flutter test` |
| Widget | Significant screens and components | `flutter test` |
| Integration | End-to-end flows on a device | `integration_test` |
| Catalogue | Every route, permission and plan-gated feature must appear in the feature catalogue | `flutter test test/docs` |

## Current size

- 256 test files in the repository, including about 145 that build widgets.
- Coverage is produced with `flutter test --coverage`.

## Rules applied to each feature

- Each feature has at least one unit test for its use case and its repository.
- Money values are compared as exact decimals, never as floating-point numbers.
- Plan gates and permissions are checked against the catalogue.
- Static analysis is run before each commit.

## Manual checks

Some behaviour depends on real hardware and is checked by hand: receipt printers, cash drawers, barcode scanners, the camera and Google Play purchases. These checks are kept in a single manual checklist so they are repeated for each release.
