# POS Offline - Mobile Point of Sale Application

A comprehensive, free, and fully offline-first Point of Sale (POS) mobile application built with Flutter. Designed specifically for food merchants and restaurants that need reliable transaction processing without internet dependency.

## Features

### Core POS Functionality
- **Sales Transactions**: Fast and intuitive product selection and checkout
- **Multiple Payment Methods**: Support for cash, credit card, and e-wallet payments
- **Real-time Calculations**: Automatic price calculation and change computation
- **Receipt Management**: Generate and print digital or thermal printer receipts

### Inventory Management
- **Product Catalog**: Manage products with prices, categories, and stock levels
- **Stock Tracking**: Real-time inventory updates with low stock alerts
- **Manual Adjustments**: Support for stock recounting and manual adjustments
- **Category Organization**: Organize products by category for easy navigation

### Analytics & Reporting
- **Sales Reports**: Daily, weekly, and monthly sales summaries
- **Payment Analytics**: Revenue breakdown by payment method
- **Top Sellers**: Identify best-selling products
- **Date Range Filtering**: Flexible report date range selection

### Data Management
- **Offline Database**: SQLite local database - no internet required
- **Automatic Backups**: Built-in backup and restore functionality
- **CSV Export**: Export sales and inventory data for analysis
- **Data Persistence**: ACID transactions ensure data consistency

## Getting Started

### Prerequisites
- Flutter 3.11+ and Dart 3.11+
- iOS 11.0+ or Android 5.0+

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/pos-app.git
cd pos-app

# Install dependencies
flutter pub get

# Run the app
flutter run
```

## Technology Stack

- **Frontend**: Flutter (Dart)
- **Database**: SQLite with sqflite
- **State Management**: Provider
- **Routing**: GetX
- **Export**: CSV
- **Localization**: Intl (Bahasa Indonesia)

## Architecture

See [ARCHITECTURE.md](ARCHITECTURE.md) for detailed architecture documentation.

## Testing

```bash
flutter test
```

## Deployment

See [DEPLOYMENT.md](DEPLOYMENT.md) for iOS and Android deployment instructions.

## License

Open Source - Free for use and modification

## Version

v1.0.0 - Initial Release
