import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/wallet_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/category_progress_bar.dart';

class SummaryScreen extends StatefulWidget {
  const SummaryScreen({super.key});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  late DateTime _selectedMonth;

  // Bulletproof Arabic month names list
  final List<String> _arabicMonths = const [
    'يناير / كانون الثاني',
    'فبراير / شباط',
    'مارس / آذار',
    'أبريل / نيسان',
    'مايو / أيار',
    'يونيو / حزيران',
    'يوليو / تموز',
    'أغسطس / آب',
    'سبتمبر / أيلول',
    'أكتوبر / تشرين الأول',
    'نوفمبر / تشرين الثاني',
    'ديسمبر / كانون الأول',
  ];

  @override
  void initState() {
    super.initState();
    _selectedMonth = DateTime.now();
  }

  void _prevMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month - 1, 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + 1, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WalletProvider>(context);

    final double income = provider.getMonthlyIncome(_selectedMonth);
    final double expense = provider.getMonthlyExpense(_selectedMonth);
    final double net = income - expense;

    final Map<String, double> breakdown = provider.getMonthlyCategoryBreakdown(_selectedMonth);

    final String monthName = _arabicMonths[_selectedMonth.month - 1];
    final String yearString = _selectedMonth.year.toString();

    return Scaffold(
      appBar: AppBar(
        title: const Text('التقرير الشهري'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 1. Month Navigation Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppTheme.darkSurface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left, color: Colors.white),
                    onPressed: _prevMonth,
                  ),
                  Text(
                    '$monthName $yearString',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right, color: Colors.white),
                    onPressed: _nextMonth,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 2. Metrics Cards
            Row(
              children: [
                Expanded(
                  child: _buildMetricCard(
                    title: 'الدخل',
                    amount: income,
                    color: AppTheme.incomeGreen,
                    icon: Icons.arrow_downward,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildMetricCard(
                    title: 'المصاريف',
                    amount: expense,
                    color: AppTheme.expenseRed,
                    icon: Icons.arrow_upward,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            
            // Net savings card
            _buildMetricCard(
              title: 'صافي التغير',
              amount: net,
              color: net >= 0 ? AppTheme.incomeGreen : AppTheme.expenseRed,
              icon: net >= 0 ? Icons.trending_up : Icons.trending_down,
              isFullWidth: true,
            ),
            const SizedBox(height: 28),

            // 3. Category Expenses Breakdown
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'تفصيل المصاريف حسب التصنيف',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: 16),

            if (breakdown.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 60),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.pie_chart_outline_outlined,
                      size: 64,
                      color: Colors.white.withOpacity(0.15),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'لا توجد مصاريف مسجلة في هذا الشهر',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white.withOpacity(0.05)),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: breakdown.length,
                  separatorBuilder: (context, index) => const Divider(color: Colors.white10),
                  itemBuilder: (context, index) {
                    final category = breakdown.keys.elementAt(index);
                    final amount = breakdown[category]!;
                    final percentage = expense > 0 ? amount / expense : 0.0;

                    return CategoryProgressBar(
                      category: category,
                      amount: amount,
                      percentage: percentage,
                    );
                  },
                ),
              ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
    bool isFullWidth = false,
  }) {
    return Container(
      width: isFullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.darkSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.15), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: isFullWidth ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.55),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${amount >= 0 ? "" : "-"}${amount.abs().toStringAsFixed(2)} د.أ',
                style: TextStyle(
                  fontSize: isFullWidth ? 22 : 18,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          if (isFullWidth)
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 22),
            ),
        ],
      ),
    );
  }
}
