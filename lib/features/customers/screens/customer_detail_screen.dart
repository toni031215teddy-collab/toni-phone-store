import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/customer_provider.dart';
import '../../../core/providers/sales_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

class CustomerDetailScreen extends StatelessWidget {
  final int customerId;
  const CustomerDetailScreen({super.key, required this.customerId});

  @override
  Widget build(BuildContext context) {
    final customerProvider = context.watch<CustomerProvider>();
    final salesProvider = context.watch<SalesProvider>();
    final customer = customerProvider.getCustomerById(customerId);
    final customerSales = salesProvider.getSalesByCustomer(customerId);
    final totalCredit = salesProvider.getCustomerCredit(customerId);
    final currency = NumberFormat('#,##0', 'en_US');

    final totalSpent = customerSales.fold<double>(
        0, (s, sale) => s + sale.amountPaid);
    final totalPurchases = customerSales.length;

    if (customer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Customer')),
        body: const Center(child: Text('Customer not found')),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Header ────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(28),
                    bottomRight: Radius.circular(28),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.arrow_back,
                              color: Colors.white),
                          onPressed: () => context.pop(),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.white70),
                          onPressed: () =>
                              context.push('/customers/$customerId/edit'),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline,
                              color: Colors.white70),
                          onPressed: () => _confirmDelete(context),
                        ),
                      ],
                    ),
                    // Avatar
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          customer.name[0].toUpperCase(),
                          style: AppTextStyles.heading
                              .copyWith(color: Colors.white, fontSize: 32),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(customer.name,
                        style: AppTextStyles.title
                            .copyWith(color: Colors.white)),
                    if (customer.phoneNumber != null) ...[
                      const SizedBox(height: 4),
                      Text(customer.phoneNumber!,
                          style: AppTextStyles.caption
                              .copyWith(color: Colors.white70)),
                    ],
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Stats row ──────────────────────────
                    Row(
                      children: [
                        _MiniStat(
                          label: 'Purchases',
                          value: '$totalPurchases',
                          icon: Icons.shopping_bag_rounded,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 10),
                        _MiniStat(
                          label: 'Total Paid',
                          value: '${currency.format(totalSpent)} ETB',
                          icon: Icons.payments_rounded,
                          color: AppColors.success,
                        ),
                        const SizedBox(width: 10),
                        _MiniStat(
                          label: 'Credit Owed',
                          value: '${currency.format(totalCredit)} ETB',
                          icon: Icons.credit_card_rounded,
                          color: totalCredit > 0
                              ? AppColors.warning
                              : AppColors.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // ── Credit alert ───────────────────────
                    if (totalCredit > 0) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.warning.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                              color: AppColors.warning.withOpacity(0.3)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded,
                                color: AppColors.warning, size: 20),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                '${customer.name} owes ${currency.format(totalCredit)} ETB',
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.warning,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // ── Purchase history ───────────────────
                    Text('Purchase History',
                        style: AppTextStyles.subtitle),
                    const SizedBox(height: 10),

                    if (customerSales.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text('No purchases yet',
                              style: AppTextStyles.caption),
                        ),
                      )
                    else
                      ...customerSales.map((sale) {
                        final date = DateTime.tryParse(sale.saleDate);
                        final formatted = date != null
                            ? DateFormat('dd MMM yyyy').format(date)
                            : sale.saleDate;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      color: AppColors.success
                                          .withOpacity(0.10),
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                                    child: const Icon(
                                        Icons.phone_android,
                                        color: AppColors.success,
                                        size: 18),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${sale.phoneBrand ?? ''} ${sale.phoneModel ?? ''}',
                                          style:
                                              AppTextStyles.subtitle
                                                  .copyWith(fontSize: 13),
                                        ),
                                        Text(formatted,
                                            style: AppTextStyles.caption),
                                      ],
                                    ),
                                  ),
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${currency.format(sale.salePrice)} ETB',
                                        style: AppTextStyles.subtitle
                                            .copyWith(
                                                fontSize: 13,
                                                color: AppColors.textDark),
                                      ),
                                      // Payment method badge
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: sale.paymentMethod ==
                                                  'credit'
                                              ? AppColors.warning
                                                  .withOpacity(0.12)
                                              : AppColors.success
                                                  .withOpacity(0.10),
                                          borderRadius:
                                              BorderRadius.circular(6),
                                        ),
                                        child: Text(
                                          sale.paymentMethod
                                              .toUpperCase(),
                                          style: AppTextStyles.caption
                                              .copyWith(
                                            color: sale.paymentMethod ==
                                                    'credit'
                                                ? AppColors.warning
                                                : AppColors.success,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),

                              // Credit details
                              if (sale.hasCredit) ...[
                                const SizedBox(height: 10),
                                const Divider(height: 1),
                                const SizedBox(height: 10),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    _SaleDetailItem(
                                      label: 'Paid',
                                      value:
                                          '${currency.format(sale.amountPaid)} ETB',
                                      color: AppColors.success,
                                    ),
                                    _SaleDetailItem(
                                      label: 'Remaining',
                                      value:
                                          '${currency.format(sale.creditAmount)} ETB',
                                      color: AppColors.warning,
                                    ),
                                    // Record payment button
                                    GestureDetector(
                                      onTap: () => _recordPayment(
                                          context, sale.id!, customerId),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text('+ Pay',
                                            style: AppTextStyles.caption
                                                .copyWith(
                                                    color: Colors.white,
                                                    fontWeight:
                                                        FontWeight.w600)),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        );
                      }),

                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ── Record payment dialog ─────────────────────────────────────────────────
  void _recordPayment(
      BuildContext context, int saleId, int customerId) async {
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Record Payment', style: AppTextStyles.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount (ETB) *',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.payments),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Record')),
        ],
      ),
    );

    if (result == true && amountCtrl.text.isNotEmpty && context.mounted) {
      final amount = double.tryParse(amountCtrl.text) ?? 0;
      if (amount > 0) {
        await context.read<SalesProvider>().recordCreditPayment(
              saleId: saleId,
              customerId: customerId,
              amount: amount,
              note: noteCtrl.text.trim().isEmpty ? null : noteCtrl.text,
            );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Payment of ${amount.toStringAsFixed(0)} ETB recorded'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    }
  }

  // ── Delete dialog ─────────────────────────────────────────────────────────
  void _confirmDelete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Customer'),
        content:
            const Text('Are you sure you want to delete this customer?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      await context.read<CustomerProvider>().deleteCustomer(customerId);
      context.pop();
    }
  }
}

class _MiniStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  const _MiniStat(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(height: 6),
            Text(value,
                style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                    fontSize: 11),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            Text(label,
                style: AppTextStyles.caption.copyWith(fontSize: 10),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _SaleDetailItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _SaleDetailItem(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppTextStyles.caption),
        Text(value,
            style: AppTextStyles.body
                .copyWith(color: color, fontWeight: FontWeight.w600, fontSize: 12)),
      ],
    );
  }
}
