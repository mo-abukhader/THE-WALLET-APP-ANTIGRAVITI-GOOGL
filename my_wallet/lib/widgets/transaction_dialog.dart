import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/wallet_provider.dart';
import '../theme/app_theme.dart';

class TransactionDialog extends StatefulWidget {
  final Transaction? transaction; // If null, we are in "Add" mode. Else, "Edit" mode.

  const TransactionDialog({
    super.key,
    this.transaction,
  });

  @override
  State<TransactionDialog> createState() => _TransactionDialogState();
}

class _TransactionDialogState extends State<TransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late String _type; // 'income' or 'expense'
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  late String _category;
  late DateTime _selectedDate;
  late String _walletId;

  @override
  void initState() {
    super.initState();
    final tx = widget.transaction;
    
    if (tx != null) {
      _type = tx.type;
      _amountController.text = tx.amount.toString();
      _descriptionController.text = tx.description;
      _category = tx.category;
      _selectedDate = tx.date;
      _walletId = tx.walletId;
    } else {
      _type = 'expense';
      _selectedDate = DateTime.now();
      _walletId = 'cash';
      _category = 'طعام'; // Default first category
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    super.initState();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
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
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _showAddCategoryDialog() {
    final categoryNameController = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text(
          'إضافة تصنيف جديد',
          textAlign: TextAlign.right,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: TextField(
          controller: categoryNameController,
          autofocus: true,
          textAlign: TextAlign.right,
          decoration: const InputDecoration(
            hintText: 'اسم التصنيف (مثل: هدايا، صحة...)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              final newCat = categoryNameController.text.trim();
              if (newCat.isNotEmpty) {
                final provider = Provider.of<WalletProvider>(context, listen: false);
                provider.addCustomCategory(newCat);
                setState(() {
                  _category = newCat;
                });
                Navigator.of(ctx).pop();
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final description = _descriptionController.text.trim();

    final provider = Provider.of<WalletProvider>(context, listen: false);
    
    if (widget.transaction != null) {
      // Edit mode
      final updatedTx = widget.transaction!.copyWith(
        type: _type,
        amount: amount,
        description: description,
        category: _category,
        date: _selectedDate,
        walletId: _walletId,
      );
      provider.updateTransaction(updatedTx);
    } else {
      // Add mode
      final newTx = Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: _type,
        amount: amount,
        description: description,
        category: _category,
        date: _selectedDate,
        walletId: _walletId,
      );
      provider.addTransaction(newTx);
    }

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WalletProvider>(context);
    final isEditMode = widget.transaction != null;

    // Ensure currently selected category is valid in provider list (if custom category list was updated)
    if (!provider.categories.contains(_category)) {
      _category = provider.categories.first;
    }

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        top: 20,
        left: 20,
        right: 20,
      ),
      decoration: const BoxDecoration(
        color: AppTheme.darkSurface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Text(
                isEditMode ? 'تعديل عملية مالية' : 'إضافة عملية جديدة',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),

              // Transaction Type Selector (Income/Expense)
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _type = 'expense'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _type == 'expense'
                              ? AppTheme.expenseRed
                              : AppTheme.darkCard,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'مصروف',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _type == 'expense' ? Colors.white : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _type = 'income'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _type == 'income'
                              ? AppTheme.incomeGreen
                              : AppTheme.darkCard,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'دخل',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _type == 'income' ? Colors.white : Colors.grey,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Amount Field
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.right,
                textDirection: TextDirection.ltr,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                decoration: InputDecoration(
                  prefixText: 'د.أ ',
                  labelText: 'المبلغ',
                  alignLabelWithHint: true,
                  floatingLabelAlignment: FloatingLabelAlignment.start,
                  suffixIcon: Icon(
                    Icons.monetization_on_outlined,
                    color: _type == 'income' ? AppTheme.incomeGreen : AppTheme.expenseRed,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال المبلغ';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount <= 0) {
                    return 'الرجاء إدخال مبلغ صحيح أكبر من صفر';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Description Field
              TextFormField(
                controller: _descriptionController,
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  labelText: 'البيان / الوصف',
                  hintText: 'غداء، راتب، مشتريات...',
                  suffixIcon: Icon(Icons.description_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'الرجاء إدخال بيان العملية';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Dropdowns Row (Wallet & Category)
              Row(
                children: [
                  // Wallet Selector
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _walletId,
                      decoration: const InputDecoration(
                        labelText: 'المحفظة',
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      items: provider.wallets.map((wallet) {
                        return DropdownMenuItem<String>(
                          value: wallet.id,
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              wallet.name,
                              style: const TextStyle(fontSize: 14),
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _walletId = val;
                          });
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Category Selector
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: _category,
                      decoration: const InputDecoration(
                        labelText: 'التصنيف',
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      items: [
                        ...provider.categories.map((cat) {
                          return DropdownMenuItem<String>(
                            value: cat,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: Text(
                                cat,
                                style: const TextStyle(fontSize: 14),
                              ),
                            ),
                          );
                        }),
                        const DropdownMenuItem<String>(
                          value: 'ADD_NEW',
                          child: Align(
                            alignment: Alignment.centerRight,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Icon(Icons.add, size: 16, color: AppTheme.primary),
                                SizedBox(width: 4),
                                Text(
                                  'تصنيف جديد',
                                  style: TextStyle(color: AppTheme.primary, fontSize: 13, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val == 'ADD_NEW') {
                          // Revert selection and trigger category dialog
                          setState(() {});
                          _showAddCategoryDialog();
                        } else if (val != null) {
                          setState(() {
                            _category = val;
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Date Picker Button
              InkWell(
                onTap: () => _selectDate(context),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'التاريخ:',
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                      Row(
                        children: [
                          Text(
                            DateFormat('yyyy-MM-dd').format(_selectedDate),
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(
                            Icons.calendar_month,
                            color: AppTheme.primary,
                            size: 20,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  isEditMode ? 'حفظ التعديلات' : 'إضافة العملية',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
