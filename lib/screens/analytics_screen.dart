import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../services/transaction_service.dart';
import '../services/auth_service.dart';

enum TimePeriod { week, month, year }

class AnalyticsScreen extends StatefulWidget {
  final List<Transaction> transactions;
  final List<Category> categories;
  final String userId;

  const AnalyticsScreen({
    super.key,
    required this.transactions,
    required this.categories,
    required this.userId,
  });

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen>
    with TickerProviderStateMixin {
  TimePeriod _selectedPeriod = TimePeriod.month;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late AnimationController _chartController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _chartAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _chartController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic));
    _chartAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _chartController, curve: Curves.easeOutBack),
    );

    _fadeController.forward();
    _slideController.forward();
    _chartController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    _chartController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredTransactions = _getFilteredTransactions();
    final totalIncome = _calculateTotal(filteredTransactions, TransactionType.credit);
    final totalExpense = _calculateTotal(filteredTransactions, TransactionType.debit);
    final netBalance = totalIncome - totalExpense;

    final expenseCategoryTotals = _getCategoryTotals(filteredTransactions, TransactionType.debit);
    final incomeCategoryTotals = _getCategoryTotals(filteredTransactions, TransactionType.credit);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics Dashboard'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: _buildPeriodSelector(),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSummaryCards(totalIncome, totalExpense, netBalance),
                const SizedBox(height: 24),
                _buildIncomeVsExpenseChart(totalIncome, totalExpense),
                const SizedBox(height: 24),
                _buildPieChartCard(
                  title: 'Expense Categories',
                  categoryTotals: expenseCategoryTotals,
                  isIncome: false,
                ),
                const SizedBox(height: 24),
                _buildPieChartCard(
                  title: 'Income Categories',
                  categoryTotals: incomeCategoryTotals,
                  isIncome: true,
                ),
                const SizedBox(height: 24),
                _buildRecentTransactions(filteredTransactions),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: SegmentedButton<TimePeriod>(
        segments: const <ButtonSegment<TimePeriod>>[
          ButtonSegment<TimePeriod>(
            value: TimePeriod.week,
            label: Text('Week'),
            icon: Icon(Icons.calendar_view_week_rounded),
          ),
          ButtonSegment<TimePeriod>(
            value: TimePeriod.month,
            label: Text('Month'),
            icon: Icon(Icons.calendar_view_month_rounded),
          ),
          ButtonSegment<TimePeriod>(
            value: TimePeriod.year,
            label: Text('Year'),
            icon: Icon(Icons.calendar_today_rounded),
          ),
        ],
        selected: <TimePeriod>{_selectedPeriod},
        onSelectionChanged: (Set<TimePeriod> newSelection) {
          setState(() {
            _selectedPeriod = newSelection.first;
          });
        },
        style: SegmentedButton.styleFrom(
          foregroundColor: Theme.of(context).colorScheme.primary,
          selectedForegroundColor: Colors.white,
          selectedBackgroundColor: Theme.of(context).colorScheme.primary,
          side: BorderSide(color: Theme.of(context).colorScheme.primary),
        ),
      ),
    );
  }

  List<Transaction> _getFilteredTransactions() {
    final now = DateTime.now();
    return widget.transactions.where((transaction) {
      switch (_selectedPeriod) {
        case TimePeriod.week:
          return transaction.date.isAfter(now.subtract(const Duration(days: 7)));
        case TimePeriod.month:
          return transaction.date.year == now.year && transaction.date.month == now.month;
        case TimePeriod.year:
          return transaction.date.year == now.year;
      }
    }).toList();
  }

  double _calculateTotal(List<Transaction> transactions, TransactionType type) {
    return transactions
        .where((t) => t.type == type)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  Map<String, double> _getCategoryTotals(List<Transaction> transactions, TransactionType type) {
    final Map<String, double> totals = {};
    for (var transaction in transactions.where((t) => t.type == type)) {
      totals.update(
        transaction.categoryId,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }
    return totals;
  }

  Widget _buildSummaryCards(double totalIncome, double totalExpense, double netBalance) {
    return AnimatedBuilder(
      animation: _chartAnimation,
      builder: (context, child) {
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.28,
                child: _buildAnimatedSummaryCard(
                  'Total Income',
                  totalIncome,
                  Icons.arrow_downward_rounded,
                  Colors.green,
                  0,
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.28,
                child: _buildAnimatedSummaryCard(
                  'Total Expense',
                  totalExpense,
                  Icons.arrow_upward_rounded,
                  Colors.red,
                  1,
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.28,
                child: _buildAnimatedSummaryCard(
                  'Net Balance',
                  netBalance,
                  Icons.account_balance_wallet_rounded,
                  Theme.of(context).colorScheme.primary,
                  2,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAnimatedSummaryCard(String title, double amount, IconData icon, Color color, int index) {
    final delay = index * 0.2;
    final animationValue = _chartAnimation.value;
    final cardAnimation = (animationValue - delay).clamp(0.0, 1.0) / (1.0 - delay);
    
    return Transform.scale(
      scale: 0.8 + (0.2 * cardAnimation),
      child: Opacity(
        opacity: cardAnimation,
        child: Card(
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  color.withOpacity(0.1),
                  color.withOpacity(0.05),
                ],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(icon, color: color, size: 24),
                    ),
                    const Spacer(),
                    Flexible(
                      child: Text(
                        '${_selectedPeriod.name.toUpperCase()}',
                        style: TextStyle(
                          color: color.withOpacity(0.7),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.0, end: amount),
                  duration: Duration(milliseconds: 800 + (index * 200)),
                  builder: (context, animatedValue, child) {
                    return Text(
                      '₹${NumberFormat('#,##0.00').format(animatedValue)}',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIncomeVsExpenseChart(double totalIncome, double totalExpense) {
    return AnimatedBuilder(
      animation: _chartAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.8 + (0.2 * _chartAnimation.value),
          child: Opacity(
            opacity: _chartAnimation.value,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Container(
                padding: const EdgeInsets.all(20.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.blue.withOpacity(0.05),
                      Colors.purple.withOpacity(0.05),
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.bar_chart_rounded,
                          color: Theme.of(context).colorScheme.primary,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Income vs Expense',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 220,
                      child: BarChart(
                        BarChartData(
                          barGroups: [
                            BarChartGroupData(
                              x: 0,
                              barRods: [
                                BarChartRodData(
                                  toY: totalIncome * _chartAnimation.value,
                                  color: Colors.green,
                                  width: 30,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ],
                              showingTooltipIndicators: [0],
                            ),
                            BarChartGroupData(
                              x: 1,
                              barRods: [
                                BarChartRodData(
                                  toY: totalExpense * _chartAnimation.value,
                                  color: Colors.red,
                                  width: 30,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ],
                              showingTooltipIndicators: [0],
                            ),
                          ],
                          titlesData: FlTitlesData(
                            show: true,
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  String text;
                                  switch (value.toInt()) {
                                    case 0:
                                      text = 'Income';
                                      break;
                                    case 1:
                                      text = 'Expense';
                                      break;
                                    default:
                                      text = '';
                                      break;
                                  }
                                  return SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    space: 4,
                                    child: Text(
                                      text,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                getTitlesWidget: (value, meta) {
                                  return Text(
                                    '₹${(value / 1000).toStringAsFixed(0)}K',
                                    style: const TextStyle(fontSize: 12),
                                  );
                                },
                                reservedSize: 50,
                              ),
                            ),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          gridData: FlGridData(
                            show: true,
                            drawVerticalLine: false,
                            horizontalInterval: 1000,
                            getDrawingHorizontalLine: (value) {
                              return FlLine(
                                color: Colors.grey.withOpacity(0.2),
                                strokeWidth: 1,
                              );
                            },
                          ),
                          borderData: FlBorderData(show: false),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPieChartCard({
    required String title,
    required Map<String, double> categoryTotals,
    required bool isIncome,
  }) {
    // Use the provided category totals
    Map<String, double> dataToUse = categoryTotals;
    
    if (dataToUse.isEmpty) {
      return AnimatedBuilder(
        animation: _chartAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: 0.8 + (0.2 * _chartAnimation.value),
            child: Opacity(
              opacity: _chartAnimation.value,
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isIncome ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                            color: isIncome ? Colors.green : Colors.red,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            title,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: Column(
                          children: [
                            Icon(
                              Icons.pie_chart_outline_rounded,
                              size: 80,
                              color: Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No ${isIncome ? 'income' : 'expense'} transactions for this period.',
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Colors.grey[500],
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    // Create a list of colors for pie chart sections
    final List<Color> colors = [
      Colors.red, Colors.blue, Colors.green, Colors.orange, Colors.purple,
      Colors.teal, Colors.pink, Colors.indigo, Colors.amber, Colors.cyan,
      Colors.deepOrange, Colors.lightBlue, Colors.lightGreen, Colors.deepPurple,
      Colors.brown, Colors.grey, Colors.blueGrey, Colors.lime, Colors.yellow,
    ];

    return AnimatedBuilder(
      animation: _chartAnimation,
      builder: (context, child) {
        // Create pie chart sections inside the animation builder
        final List<PieChartSectionData> sections = [];
        int colorIndex = 0;
        
        dataToUse.forEach((categoryId, amount) {
          final category = widget.categories.firstWhere(
                (cat) => cat.id == categoryId,
            orElse: () => Category(
              id: 'unknown',
              name: 'Unknown',
              color: Colors.grey.value,
              icon: Icons.help_outline,
              isIncome: isIncome,
            ),
          );
          
          // Ensure minimum radius for visibility
          final radius = (80 * _chartAnimation.value).clamp(20.0, 80.0);
          
          sections.add(
            PieChartSectionData(
              color: Color(category.color),
              value: amount,
              title: amount > 0 ? '₹${NumberFormat('#,##0').format(amount)}' : '',
              radius: radius,
              titleStyle: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              badgeWidget: Icon(
                category.icon,
                color: Colors.white,
                size: 16,
              ),
              badgePositionPercentageOffset: 1.0,
            ),
          );
          colorIndex++;
        });

        return Transform.scale(
          scale: 0.8 + (0.2 * _chartAnimation.value),
          child: Opacity(
            opacity: _chartAnimation.value,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isIncome ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                          color: isIncome ? Colors.green : Colors.red,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      height: 250,
                      child: PieChart(
                        PieChartData(
                          sections: sections,
                          centerSpaceRadius: 50,
                          sectionsSpace: 2,
                          borderData: FlBorderData(show: false),
                          pieTouchData: PieTouchData(
                            touchCallback: (FlTouchEvent event, pieTouchResponse) {
                              // Handle touch events if needed
                            },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildLegend(dataToUse, isIncome),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLegend(Map<String, double> categoryTotals, bool isIncome) {
    return Wrap(
      spacing: 8.0,
      runSpacing: 8.0,
      children: categoryTotals.entries.map((entry) {
        final category = widget.categories.firstWhere(
              (cat) => cat.id == entry.key,
          orElse: () => Category(
            id: 'unknown',
            name: 'Unknown',
            color: Colors.grey.value,
            icon: Icons.help_outline,
            isIncome: isIncome,
          ),
        );
        return AnimatedContainer(
          duration: Duration(milliseconds: 300 + (categoryTotals.keys.toList().indexOf(entry.key) * 100)),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Color(category.color).withOpacity(0.1),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Color(category.color).withOpacity(0.3)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(category.color),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                category.name,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(category.color),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRecentTransactions(List<Transaction> transactions) {
    final recent = transactions.take(5).toList();
    if (recent.isEmpty) {
      return const SizedBox.shrink();
    }
    
    return AnimatedBuilder(
      animation: _slideAnimation,
      builder: (context, child) {
        return Card(
          elevation: 8,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      color: Theme.of(context).colorScheme.primary,
                      size: 28,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      'Recent Transactions',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: recent.length,
                  itemBuilder: (context, index) {
                    final transaction = recent[index];
                    final category = Provider.of<TransactionService>(context)
                        .getCategoryById(transaction.categoryId);
                    final isCredit = transaction.type == TransactionType.credit;
                    final amountColor = isCredit ? Colors.green : Colors.red;
                    final iconColor = category != null ? Color(category.color) : Colors.grey;

                    return AnimatedContainer(
                      duration: Duration(milliseconds: 300 + (index * 100)),
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: iconColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              category?.icon ?? Icons.category_rounded,
                              color: iconColor,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  transaction.title,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  '${category?.name ?? 'N/A'} • ${DateFormat('MMM dd').format(transaction.date)}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${isCredit ? '+' : '-'} ₹${NumberFormat('#,##0.00').format(transaction.amount)}',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: amountColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}