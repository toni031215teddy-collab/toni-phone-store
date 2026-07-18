import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/customer_provider.dart';
import '../../../core/providers/sales_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

class CustomerListScreen extends StatefulWidget {
  const CustomerListScreen({super.key});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<CustomerProvider>();
    final sales = context.watch<SalesProvider>();
    final currency = NumberFormat('#,##0', 'en_US');

    final customers = _search.isEmpty
        ? provider.customers
        : provider.customers
            .where((c) =>
                c.name.toLowerCase().contains(_search.toLowerCase()) ||
                (c.phoneNumber?.contains(_search) ?? false))
            .toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // ── Header ──────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
              decoration: const BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Customers',
                      style: AppTextStyles.title
                          .copyWith(color: Colors.white, fontSize: 20)),
                  const SizedBox(height: 2),
                  Text('${provider.customers.length} total customers',
                      style: AppTextStyles.caption
                          .copyWith(color: Colors.white60)),
                  const SizedBox(height: 16),
                  // Search bar
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search by name or phone number...',
                      hintStyle: AppTextStyles.caption
                          .copyWith(color: Colors.grey),
                      prefixIcon: const Icon(Icons.search,
                          color: AppColors.textGrey, size: 20),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: EdgeInsets.zero,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onChanged: (v) => setState(() => _search = v),
                  ),
                ],
              ),
            ),

            // ── Customer list ────────────────────────────
            Expanded(
              child: customers.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.08),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.people_outline,
                                size: 52, color: AppColors.primary),
                          ),
                          const SizedBox(height: 16),
                          Text('No customers yet',
                              style: AppTextStyles.subtitle),
                          const SizedBox(height: 6),
                          Text('Add your first customer below',
                              style: AppTextStyles.caption),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
                      itemCount: customers.length,
                      itemBuilder: (context, index) {
                        final customer = customers[index];
                        final customerSales =
                            sales.getSalesByCustomer(customer.id!);
                        final totalSpent = customerSales.fold<double>(
                            0, (s, sale) => s + sale.salePrice);

                        return GestureDetector(
                          onTap: () =>
                              context.push('/customers/${customer.id}'),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                // Avatar
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.12),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Center(
                                    child: Text(
                                      customer.name[0].toUpperCase(),
                                      style: AppTextStyles.title.copyWith(
                                        color: AppColors.primary,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Info
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(customer.name,
                                          style: AppTextStyles.subtitle
                                              .copyWith(fontSize: 14)),
                                      const SizedBox(height: 3),
                                      if (customer.phoneNumber != null)
                                        Row(
                                          children: [
                                            const Icon(Icons.phone,
                                                size: 12,
                                                color: AppColors.textGrey),
                                            const SizedBox(width: 4),
                                            Text(customer.phoneNumber!,
                                                style: AppTextStyles.caption),
                                          ],
                                        ),
                                    ],
                                  ),
                                ),

                                // Stats
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (customerSales.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: AppColors.success
                                              .withOpacity(0.10),
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          '${currency.format(totalSpent)} ETB',
                                          style: AppTextStyles.caption.copyWith(
                                            color: AppColors.success,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${customerSales.length} purchase${customerSales.length == 1 ? '' : 's'}',
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),

                                const SizedBox(width: 6),
                                const Icon(Icons.chevron_right,
                                    color: AppColors.textGrey, size: 18),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/customers/add'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.person_add, color: Colors.white),
        label: Text('Add Customer',
            style: AppTextStyles.body
                .copyWith(color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
