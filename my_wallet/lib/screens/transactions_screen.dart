import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/wallet.dart';
import '../providers/wallet_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/transaction_dialog.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  bool _showFilters = false;

  void _showEditTransactionBottomSheet(BuildContext context, tx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => TransactionDialog(transaction: tx),
    );
  }

  void _confirmDeleteTransaction(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'تأكيد الحذف',
          textAlign: TextAlign.right,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: const Text(
          'هل أنت متأكد من رغبتك في حذف هذه العملية؟',
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Provider.of<WalletProvider>(context, listen: false).deleteTransaction(id);
              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('تم حذف العملية بنجاح', textAlign: TextAlign.right),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text(
              'حذف',
              style: TextStyle(color: AppTheme.expenseRed),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _selectDateRange(BuildContext context, WalletProvider provider) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      initialDateRange: provider.filterDateRange,
      locale: const Locale('ar', ''),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppTheme.primary,
              onPrimary: Colors.white,
              surface: AppTheme.darkSurface,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      provider.setFilterDateRange(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WalletProvider>(context);
    final wallets = provider.wallets;
    final transactions = provider.filteredTransactions;

    // Check if any filter is active
    final bool isFilterActive = provider.filterWalletId != 'all' ||
        provider.filterType != 'all' ||
        provider.filterCategory != 'all' ||
        provider.filterDateRange != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('سجل العمليات'),
        actions: [
          IconButton(
            icon: Icon(
              _showFilters ? Icons.filter_alt_off : Icons.filter_alt,
              color: isFilterActive ? AppTheme.primary : Colors.white,
            ),
            onPressed: () {
              setState(() {
                _showFilters = !_showFilters;
              });
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Collapsible Filters Section
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            height: _showFilters ? null : 0,
            child: _showFilters
                ? Container(
                    margin: const EdgeInsets.all(12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.darkSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withOpacity(0.05)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Row 1: Wallet & Type Filters
                        Row(
                          children: [
                            // Wallet Filter
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: provider.filterWalletId,
                                decoration: const InputDecoration(
                                  labelText: 'المحفظة',
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: 'all',
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Text('كل المحافظ', style: TextStyle(fontSize: 13)),
                                    ),
                                  ),
                                  ...wallets.map((w) {
                                    return DropdownMenuItem<String>(
                                      value: w.id,
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Text(w.name, style: const TextStyle(fontSize: 13)),
                                      ),
                                    );
                                  }),
                                ],
                                onChanged: (val) {
                                  if (val != null) provider.setFilterWalletId(val);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),
                            
                            // Type Filter
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: provider.filterType,
                                decoration: const InputDecoration(
                                  labelText: 'نوع العملية',
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                items: const [
                                  DropdownMenuItem<String>(
                                    value: 'all',
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Text('الكل', style: TextStyle(fontSize: 13)),
                                    ),
                                  ),
                                  DropdownMenuItem<String>(
                                    value: 'income',
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Text('دخل (+)', style: TextStyle(fontSize: 13)),
                                    ),
                                  ),
                                  DropdownMenuItem<String>(
                                    value: 'expense',
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Text('مصروف (-)', style: TextStyle(fontSize: 13)),
                                    ),
                                  ),
                                ],
                                onChanged: (val) {
                                  if (val != null) provider.setFilterType(val);
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Row 2: Category & Date Range
                        Row(
                          children: [
                            // Category Filter
                            Expanded(
                              child: DropdownButtonFormField<String>(
                                value: provider.filterCategory,
                                decoration: const InputDecoration(
                                  labelText: 'التصنيف',
                                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: 'all',
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: Text('كل التصنيفات', style: TextStyle(fontSize: 13)),
                                    ),
                                  ),
                                  ...provider.categories.map((c) {
                                    return DropdownMenuItem<String>(
                                      value: c,
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: Text(c, style: const TextStyle(fontSize: 13)),
                                      ),
                                    );
                                  }),
                                ],
                                onChanged: (val) {
                                  if (val != null) provider.setFilterCategory(val);
                                },
                              ),
                            ),
                            const SizedBox(width: 10),

                            // Date Range Picker Button
                            Expanded(
                              child: InkWell(
                                onTap: () => _selectDateRange(context, provider),
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  height: 48,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: AppTheme.darkCard,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          provider.filterDateRange == null
                                              ? 'تحديد فترة'
                                              : '${DateFormat('MM/dd').format(provider.filterDateRange!.start)} - ${DateFormat('MM/dd').format(provider.filterDateRange!.end)}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: provider.filterDateRange == null ? Colors.grey : Colors.white,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const Icon(Icons.date_range, color: AppTheme.primary, size: 18),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        
                        // Clear Filter Button
                        if (isFilterActive) ...[
                          const SizedBox(height: 12),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              foregroundColor: AppTheme.expenseRed,
                              padding: const EdgeInsets.symmetric(vertical: 8),
                            ),
                            onPressed: () => provider.clearFilters(),
                            icon: const Icon(Icons.clear_all, size: 18),
                            label: const Text('إعادة تعيين الفلاتر', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                          ),
                        ]
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),

          // 2. Active Filter Chips Row
          if (isFilterActive && !_showFilters)
            Container(
              height: 40,
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  // Wallet Chip
                  if (provider.filterWalletId != 'all')
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Chip(
                        label: Text(
                          wallets.firstWhere((w) => w.id == provider.filterWalletId).name,
                          style: const TextStyle(fontSize: 11),
                        ),
                        onDeleted: () => provider.setFilterWalletId('all'),
                      ),
                    ),
                  
                  // Type Chip
                  if (provider.filterType != 'all')
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Chip(
                        label: Text(
                          provider.filterType == 'income' ? 'دخل' : 'مصروف',
                          style: const TextStyle(fontSize: 11),
                        ),
                        onDeleted: () => provider.setFilterType('all'),
                      ),
                    ),
                  
                  // Category Chip
                  if (provider.filterCategory != 'all')
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Chip(
                        label: Text(
                          provider.filterCategory,
                          style: const TextStyle(fontSize: 11),
                        ),
                        onDeleted: () => provider.setFilterCategory('all'),
                      ),
                    ),

                  // Date Range Chip
                  if (provider.filterDateRange != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4.0),
                      child: Chip(
                        label: Text(
                          '${DateFormat('MM-dd').format(provider.filterDateRange!.start)} إلى ${DateFormat('MM-dd').format(provider.filterDateRange!.end)}',
                          style: const TextStyle(fontSize: 11),
                        ),
                        onDeleted: () => provider.setFilterDateRange(null),
                      ),
                    ),
                  
                  // Clear All
                  TextButton(
                    onPressed: () => provider.clearFilters(),
                    child: const Text('مسح الكل', style: TextStyle(fontSize: 12, color: AppTheme.expenseRed)),
                  ),
                ],
              ),
            ),

          // 3. Transactions List Section
          Expanded(
            child: transactions.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_outlined,
                          size: 64,
                          color: Colors.white.withOpacity(0.15),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'لا توجد عمليات تطابق الفلاتر المحددة',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.4),
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    itemCount: transactions.length,
                    itemBuilder: (context, index) {
                      final tx = transactions[index];
                      // Find wallet name
                      final wallet = wallets.firstWhere(
                        (w) => w.id == tx.walletId,
                        orElse: () => Wallet(id: '', name: 'غير معروف', initialBalance: 0, currentBalance: 0),
                      );

                      return TransactionTile(
                        transaction: tx,
                        walletName: wallet.name,
                        onTap: () => _showEditTransactionBottomSheet(context, tx),
                        onDelete: () => _confirmDeleteTransaction(context, tx.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
