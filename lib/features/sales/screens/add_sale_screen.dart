import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/phone_provider.dart';
import '../../../core/providers/customer_provider.dart';
import '../../../core/providers/sales_provider.dart';
import '../../../core/models/sale_model.dart';
import '../../../core/models/customer_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

class AddSaleScreen extends StatefulWidget {
  final int phoneId;
  const AddSaleScreen({super.key, required this.phoneId});

  @override
  State<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends State<AddSaleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _salePriceController = TextEditingController();
  final _amountPaidController = TextEditingController();
  final _notesController = TextEditingController();
  final _warrantyController = TextEditingController(text: '0');

  CustomerModel? _selectedCustomer;
  String _paymentMethod = 'cash';
  bool _isLoading = false;

  double get _salePrice =>
      double.tryParse(_salePriceController.text) ?? 0;
  double get _amountPaid =>
      double.tryParse(_amountPaidController.text) ?? 0;
  double get _creditAmount =>
      (_salePrice - _amountPaid).clamp(0.0, double.infinity);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final phone =
          context.read<PhoneProvider>().getPhoneById(widget.phoneId);
      if (phone != null) {
        _salePriceController.text =
            phone.sellingPrice.toStringAsFixed(0);
        _amountPaidController.text =
            phone.sellingPrice.toStringAsFixed(0);
      }
    });
  }

  @override
  void dispose() {
    _salePriceController.dispose();
    _amountPaidController.dispose();
    _notesController.dispose();
    _warrantyController.dispose();
    super.dispose();
  }

  Future<void> _addNewCustomer() async {
    final nameCtrl = TextEditingController();
    final phoneCtrl = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('New Customer', style: AppTextStyles.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                  labelText: 'Name *', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Add')),
        ],
      ),
    );
    if (result == true && nameCtrl.text.isNotEmpty && mounted) {
      final customer = CustomerModel(
        name: nameCtrl.text.trim(),
        phoneNumber: phoneCtrl.text.trim().isEmpty
            ? null
            : phoneCtrl.text.trim(),
        createdAt: DateTime.now().toIso8601String(),
      );
      final id =
          await context.read<CustomerProvider>().addCustomer(customer);
      final added =
          context.read<CustomerProvider>().getCustomerById(id);
      setState(() => _selectedCustomer = added);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCustomer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a customer')),
      );
      return;
    }
    if (_paymentMethod == 'credit' && _amountPaid >= _salePrice) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'For credit, amount paid must be less than sale price')),
      );
      return;
    }

    setState(() => _isLoading = true);

    final double finalAmountPaid =
        _paymentMethod == 'credit' ? _amountPaid : _salePrice;
    final double finalCredit =
        _paymentMethod == 'credit' ? _creditAmount : 0;

    final sale = SaleModel(
      phoneId: widget.phoneId,
      customerId: _selectedCustomer!.id!,
      salePrice: _salePrice,
      amountPaid: finalAmountPaid,
      creditAmount: finalCredit,
      paymentMethod: _paymentMethod,
      warrantyMonths: int.tryParse(_warrantyController.text) ?? 0,
      saleDate: DateTime.now().toIso8601String(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
      createdAt: DateTime.now().toIso8601String(),
    );

    final salesProvider = context.read<SalesProvider>();
    final phoneProvider = context.read<PhoneProvider>();
    final saleId = await salesProvider.addSale(sale);
    await phoneProvider.markAsSold(widget.phoneId);

    setState(() => _isLoading = false);
    if (mounted) {
      context.pushReplacement('/sales/$saleId/receipt');
    }
  }

  @override
  Widget build(BuildContext context) {
    final phone =
        context.watch<PhoneProvider>().getPhoneById(widget.phoneId);
    final customers = context.watch<CustomerProvider>().customers;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Record Sale')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            // Phone info card
            if (phone != null)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.primary.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.phone_android,
                          color: AppColors.primary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${phone.brand} ${phone.model}',
                            style: AppTextStyles.subtitle),
                        Text(
                            '${phone.storage ?? ''} ${phone.color ?? ''}',
                            style: AppTextStyles.caption),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),

            // Customer
            Text('Customer', style: AppTextStyles.subtitle),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<CustomerModel>(
                    value: _selectedCustomer,
                    hint: Text('Select customer',
                        style: AppTextStyles.caption),
                    decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person)),
                    items: customers
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c.name),
                            ))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedCustomer = v),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: _addNewCustomer,
                  icon: const Icon(Icons.person_add),
                  tooltip: 'New Customer',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Sale price
            Text('Sale Price', style: AppTextStyles.subtitle),
            const SizedBox(height: 8),
            TextFormField(
              controller: _salePriceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Sale Price (ETB) *',
                prefixIcon: Icon(Icons.payments),
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
              validator: (v) =>
                  v == null || v.isEmpty ? 'Enter sale price' : null,
            ),
            const SizedBox(height: 16),

            // Payment method
            Text('Payment Method', style: AppTextStyles.subtitle),
            const SizedBox(height: 8),
            Row(
              children: [
                _PaymentChip(
                  label: 'Cash',
                  icon: Icons.money,
                  selected: _paymentMethod == 'cash',
                  color: AppColors.success,
                  onTap: () => setState(() {
                    _paymentMethod = 'cash';
                    _amountPaidController.text =
                        _salePriceController.text;
                  }),
                ),
                const SizedBox(width: 8),
                _PaymentChip(
                  label: 'Transfer',
                  icon: Icons.mobile_friendly,
                  selected: _paymentMethod == 'transfer',
                  color: AppColors.primary,
                  onTap: () => setState(() {
                    _paymentMethod = 'transfer';
                    _amountPaidController.text =
                        _salePriceController.text;
                  }),
                ),
                const SizedBox(width: 8),
                _PaymentChip(
                  label: 'Credit',
                  icon: Icons.credit_card,
                  selected: _paymentMethod == 'credit',
                  color: AppColors.warning,
                  onTap: () => setState(() {
                    _paymentMethod = 'credit';
                    _amountPaidController.text = '';
                  }),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Credit fields — only show when credit is selected
            if (_paymentMethod == 'credit') ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.warning.withOpacity(0.07),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: AppColors.warning.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.warning_amber_rounded,
                            color: AppColors.warning, size: 18),
                        const SizedBox(width: 6),
                        Text('Credit Sale',
                            style: AppTextStyles.subtitle.copyWith(
                                color: AppColors.warning, fontSize: 14)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _amountPaidController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Amount Paid Now (ETB) *',
                        prefixIcon: Icon(Icons.payments_outlined),
                        border: OutlineInputBorder(),
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (v) {
                        if (_paymentMethod != 'credit') return null;
                        if (v == null || v.isEmpty) return 'Enter amount paid';
                        final paid = double.tryParse(v) ?? 0;
                        if (paid >= _salePrice) {
                          return 'Must be less than sale price for credit';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    // Credit summary
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          _CreditRow('Sale Price',
                              '${_salePrice.toStringAsFixed(0)} ETB',
                              color: AppColors.textDark),
                          _CreditRow('Paid Now',
                              '${_amountPaid.toStringAsFixed(0)} ETB',
                              color: AppColors.success),
                          const Divider(height: 16),
                          _CreditRow('Remaining Credit',
                              '${_creditAmount.toStringAsFixed(0)} ETB',
                              color: AppColors.warning,
                              bold: true),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Warranty
            TextFormField(
              controller: _warrantyController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Warranty (months)',
                prefixIcon: Icon(Icons.verified_user),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // Notes
            TextFormField(
              controller: _notesController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.notes),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _save,
                icon: const Icon(Icons.sell),
                label: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Complete Sale',
                        style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ── Credit summary row ────────────────────────────────────────────────────────
class _CreditRow extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool bold;
  const _CreditRow(this.label, this.value,
      {required this.color, this.bold = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTextStyles.body
                  .copyWith(color: AppColors.textGrey, fontSize: 12)),
          Text(value,
              style: AppTextStyles.body.copyWith(
                color: color,
                fontSize: 13,
                fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              )),
        ],
      ),
    );
  }
}

// ── Payment chip ──────────────────────────────────────────────────────────────
class _PaymentChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _PaymentChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? color : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? color : Colors.grey.shade300,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: color.withOpacity(0.3),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    )
                  ]
                : [],
          ),
          child: Column(
            children: [
              Icon(icon,
                  size: 20, color: selected ? Colors.white : color),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: selected ? Colors.white : AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
