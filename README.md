# PosSwift: offline-first point of sale

PosSwift is a point-of-sale platform for small and medium retailers. It runs on Android tablets and phones at the counter and on Windows for back-office work. It is built for shops that need reliable sales without a constant internet connection, and it supports English, French and Arabic, including right-to-left layout.

- **Website:** [posswift.com](https://posswift.com)
- **Android app:** published on Google Play (version 1.1.0)
- **Windows app:** installer with automatic updates
- **Code samples in this repository:** see [`samples/`](samples/)

This repository is a portfolio showcase. It contains screenshots, architecture notes, a feature summary, the testing approach, and a few representative code samples. The full application source is not published here.

## Highlights

| Area | What it covers |
|---|---|
| Offline-first | Sales, stock, receipts and reports run on the device with no connection. Licence checks use signed tokens that verify offline. |
| Money handling | Exact decimal arithmetic end to end, including storage in SQLite, so totals never drift from floating-point rounding. |
| Localisation | English, French and Arabic with right-to-left layout, including receipts and PDF documents. Number and date formats follow the locale. |
| Compliance | Moroccan ICE number on client invoices. |
| Operations | Cash-drawer and receipt-printer support, close-of-day reports, audit log, supplier invoices, expenses, damaged and lost stock. |
| Quality | 256 test files: unit, widget and integration tests, plus a test that keeps the feature catalogue in step with the code. |

## Screenshots

Screenshots of the Android tablet interface, in French. The data shown is fictitious.

| Dashboard | Point of sale |
|---|---|
| ![Dashboard](screenshots/02_Tableau_de_bord.jpg) | ![Point of sale](screenshots/01_Point_de_Vente.jpg) |

| Products | Inventory |
|---|---|
| ![Products](screenshots/04_Produits.jpg) | ![Inventory](screenshots/10_Inventaire.jpg) |

All ten screenshots are in [`screenshots/`](screenshots/).

## Architecture

See [`docs/architecture.md`](docs/architecture.md) for the layer diagram and the provider chain.

## Feature summary

See [`docs/features.md`](docs/features.md) for a summary of the app's features by area.

## Testing

See [`docs/testing.md`](docs/testing.md) for the test layers, device checks and release gates.

## Roadmap

See [`docs/roadmap.md`](docs/roadmap.md). Work in progress is an on-device AI assistant: supplier-invoice import, reorder suggestions, store questions and voice entry. These are documented in an implementation plan, with offline use and privacy as hard requirements.

## Code samples

The [`samples/`](samples/) folder contains:

- `dart/decimal_converter.dart`: storing exact decimal values in SQLite through a Drift type converter.
- `dart/sales_dao_revenue_sample.dart`: a Drift data-access method that aggregates revenue with exact decimal arithmetic.
- `dart/license_token_verifier.dart`: verification of Ed25519-signed licence tokens offline, with device binding and expiry handling. The bundled public-key asset is not included.

Samples are extracted for review and are not runnable on their own.

## Contact

Radouane El Ayachi. For enquiries, use the contact form at [posswift.com](https://posswift.com).

---

© Radouane El Ayachi. All rights reserved. The samples are shared for portfolio review only and may not be copied, reused or redistributed.
