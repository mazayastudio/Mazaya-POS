# POS App Architecture

## Overview

The POS App follows a clean, layered architecture that separates concerns and promotes maintainability, testability, and reusability.

## Layer Structure

### 1. Presentation Layer (UI)
**Location**: `lib/screens/`, `lib/widgets/`

- **Screens**: Complete UI pages (HomeScreen, POSScreen, ProductsScreen, ReportsScreen, SettingsScreen)
- **Widgets**: Reusable UI components
- **Responsibility**: Render UI, capture user input, display state from providers

**Technologies**:
- Flutter Material Design
- Provider for state management integration

### 2. State Management Layer
**Location**: `lib/providers/`

**Components**:
- `ProductProvider`: Manages product state and operations
- `TransactionProvider`: Manages shopping cart and transaction state

**Responsibilities**:
- Provide reactive state management using Provider pattern
- Handle state mutations and notifications
- Bridge between UI and business logic

**Technologies**:
- Provider (v6.0.0)
- ChangeNotifier for reactive updates

### 3. Business Logic Layer
**Location**: `lib/repositories/`

**Components**:
- `ProductRepository`: Product CRUD and queries
- `TransactionRepository`: Transaction management and analytics

**Responsibilities**:
- Implement business rules
- Abstract database operations
- Provide clean API for providers

**Pattern**: Repository pattern with dependency injection

### 4. Data Access Layer
**Location**: `lib/services/`

**Components**:
- `DatabaseService`: SQLite database management
- `BackupService`: Database backup/restore
- `CsvService`: CSV export functionality

**Responsibilities**:
- Database initialization and schema management
- Raw CRUD operations
- Data persistence and backup

**Technologies**:
- sqflite (v2.3.0+1) - SQLite wrapper
- path_provider - Platform-specific paths
- csv - CSV generation
- share_plus - File sharing

### 5. Data Models
**Location**: `lib/models/`

**Models**:
- `Product`: Product entity with price, stock, category
- `PosTransaction`: Transaction entity with payment method
- `TransactionItem`: Individual items in a transaction

**Responsibilities**:
- Define data structures
- Provide serialization/deserialization (toMap/fromMap)

## Data Flow

### Add to Cart Flow
```
User Input (POSScreen)
  ↓
TransactionProvider.addToCart()
  ↓
_currentCart (in-memory list)
  ↓
Update UI (rebuild with new cart state)
```

### Checkout Flow
```
TransactionProvider.checkout()
  ↓
TransactionRepository.createTransaction()
  ↓
DatabaseService (SQLite transaction)
  ├─→ Insert transaction
  ├─→ Insert transaction items
  └─→ ACID guarantee
  ↓
ProductRepository.decreaseStock() (for each item)
  ↓
ProductProvider.loadProducts() (refresh inventory)
  ↓
Update UI with new transaction
```

### Report Generation
```
ReportsScreen Date Selection
  ↓
TransactionProvider.getTransactionsByDateRange()
  ↓
TransactionRepository (SQL query)
  ↓
DatabaseService.rawQuery()
  ↓
Display results in ReportsScreen
```

## Database Schema

### Products Table
```sql
CREATE TABLE products (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  price REAL NOT NULL,
  stock INTEGER NOT NULL,
  category TEXT NOT NULL,
  created_at TEXT NOT NULL
)
```

### Transactions Table
```sql
CREATE TABLE transactions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  total_amount REAL NOT NULL,
  payment_method TEXT NOT NULL,
  timestamp TEXT NOT NULL
)
```

### Transaction Items Table
```sql
CREATE TABLE transaction_items (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  transaction_id INTEGER NOT NULL,
  product_id INTEGER NOT NULL,
  product_name TEXT NOT NULL,
  quantity INTEGER NOT NULL,
  unit_price REAL NOT NULL,
  subtotal REAL NOT NULL,
  FOREIGN KEY (transaction_id) REFERENCES transactions (id) ON DELETE CASCADE
)
```

## State Management Details

### ProductProvider State
- `_products`: List of all products
- `_categories`: List of unique product categories
- `_isLoading`: Loading state
- `_error`: Error messages

### TransactionProvider State
- `_currentCart`: List of items in shopping cart
- `_transactions`: List of all transactions
- `_isLoading`: Loading state
- `_error`: Error messages
- `_totalRevenue`: Total revenue from all transactions

## Dependency Injection

Dependencies are injected at the main.dart level using MultiProvider:

```dart
MultiProvider(
  providers: [
    Provider<DatabaseService>.value(value: dbService),
    Provider<ProductRepository>(create: (_) => ProductRepository(dbService)),
    Provider<TransactionRepository>(create: (_) => TransactionRepository(dbService)),
    ChangeNotifierProvider(create: (context) => ProductProvider(...)),
    ChangeNotifierProvider(create: (context) => TransactionProvider(...)),
  ],
  child: MaterialApp(...)
)
```

## Error Handling

- Errors are stored in provider `_error` field
- UI displays errors via SnackBar
- Database operations use try-catch blocks
- ACID transactions ensure consistency on failure

## Performance Considerations

### Database
- Indexed queries on frequently accessed columns (category, transaction timestamp)
- ACID transactions ensure consistency
- Efficient SQL queries with proper WHERE clauses

### State Management
- Provider only notifies listeners when state actually changes
- Cart operations are in-memory until checkout
- Lazy loading of transaction history

### UI
- Responsive design adapts to screen size
- ListView and GridView use efficient rendering
- Images are cached and reused

## Testing

### Unit Tests
- Repository tests: Mock database operations
- Provider tests: Verify state changes and business logic
- Service tests: Verify data operations

### Widget Tests
- Screen rendering tests
- User interaction tests
- Provider integration tests

## Scalability

The architecture supports easy addition of:
- New screens: Add screen + provider binding
- New data models: Add model + repository
- New services: Add service + dependency injection
- New payment methods: Extend Transaction model
- Cloud sync: Wrap repository with sync layer

## Security

- Local-only SQLite database (no network exposure)
- ACID transactions ensure data integrity
- Optional encryption for backup files (future enhancement)
- No sensitive data in logs
