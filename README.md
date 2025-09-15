# Expense Tracker Flutter App

A modern, feature-rich expense tracking application built with Flutter. Track your expenses, manage categories, and view detailed statistics with beautiful charts.

## Features

- 📱 **Modern UI**: Clean, responsive design with Material 3
- 💰 **Expense Management**: Add, edit, and delete expenses
- 🏷️ **Category Management**: Create and manage custom categories
- 📊 **Statistics**: Visual charts and breakdowns by category
- 🔍 **Filtering & Sorting**: Filter by date ranges and sort by different criteria
- 💾 **Local Storage**: Data persists between app sessions
- 📈 **Charts**: Beautiful pie charts showing expense distribution

## Screenshots

The app includes three main screens:
- **Home**: View all expenses with filtering and sorting options
- **Statistics**: Visual charts and category breakdowns
- **Categories**: Manage expense categories

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / VS Code with Flutter extensions
- Android device/emulator or iOS simulator

### Installation

1. **Clone or download this project**
   ```bash
   git clone <repository-url>
   cd expense_tracker
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the application**
   ```bash
   flutter run
   ```

### Dependencies

The app uses the following key dependencies:
- `shared_preferences`: For local data storage
- `intl`: For date formatting
- `fl_chart`: For beautiful charts and graphs
- `uuid`: For generating unique IDs

## Project Structure

```
lib/
├── main.dart                 # App entry point and main navigation
├── models/
│   ├── expense.dart         # Expense data model
│   └── category.dart        # Category data model
├── screens/
│   ├── home_screen.dart     # Main expenses list screen
│   ├── add_expense_screen.dart # Add/edit expense form
│   ├── categories_screen.dart  # Category management
│   └── statistics_screen.dart  # Charts and analytics
└── widgets/
    └── expense_card.dart    # Reusable expense card widget
```

## Usage

### Adding Expenses
1. Tap the "+" button on the home screen
2. Fill in the expense details (title, amount, category, date, description)
3. Tap "Save" to add the expense

### Managing Categories
1. Navigate to the "Categories" tab
2. Tap "+" to add a new category
3. Choose a name, color, and icon for your category
4. Edit or delete existing categories using the menu

### Viewing Statistics
1. Navigate to the "Statistics" tab
2. Select a time period (This Week, This Month, This Year, All Time)
3. View pie charts and category breakdowns

### Filtering and Sorting
- Use the filter dropdown to show expenses by time period
- Use the sort dropdown to sort by date, amount, or category

## Features in Detail

### Expense Management
- Add expenses with title, amount, category, date, and optional description
- Edit existing expenses by tapping on them
- Delete expenses with confirmation dialog
- Real-time total calculation

### Category System
- Pre-defined categories: Food, Transport, Shopping, Entertainment, Bills, Healthcare
- Custom category creation with color and icon selection
- Category-based expense filtering
- Visual category indicators

### Statistics & Analytics
- Pie charts showing expense distribution by category
- Time period filtering (week, month, year, all time)
- Category breakdown with percentages
- Total expense calculations

### Data Persistence
- All data is stored locally using SharedPreferences
- No internet connection required
- Data persists between app sessions

## Customization

### Adding New Categories
The app comes with 6 default categories, but you can add unlimited custom categories with:
- Custom names
- Color selection from 8 predefined colors
- Icon selection from 10 predefined icons

### Styling
The app uses Material 3 design system and can be easily customized by modifying the theme in `main.dart`.

## Future Enhancements

Potential features for future versions:
- Export data to CSV/PDF
- Budget tracking and alerts
- Recurring expenses
- Multiple currency support
- Cloud sync
- Receipt photo attachments
- Expense sharing

## Troubleshooting

### Common Issues

1. **App won't start**: Make sure you have Flutter SDK installed and run `flutter doctor`
2. **Dependencies issues**: Run `flutter clean` then `flutter pub get`
3. **Build errors**: Check that your Flutter version is 3.0.0 or higher

### Getting Help

If you encounter any issues:
1. Check the Flutter documentation
2. Ensure all dependencies are properly installed
3. Try running `flutter clean` and rebuilding

## License

This project is open source and available under the MIT License.

## Contributing

Contributions are welcome! Feel free to submit issues, feature requests, or pull requests.

---

**Happy Expense Tracking! 💰📱**
