import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/phone_provider.dart';
import '../../../core/providers/sales_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../widgets/stat_card.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final phones = context.watch<PhoneProvider>();
    final sales = context.watch<SalesProvider>();
    final currency = NumberFormat('#,##0', 'en_US');

    // ── Calculations ──────────────────────────────────────────────────────────
    final totalRevenue =
        sales.sales.fold<double>(0, (s, sale) => s + sale.amountPaid);
    final totalProfit = sales.sales.fold<double>(0, (s, sale) {
      final phone = phones.getPhoneById(sale.phoneId);
      if (phone == null) return s;
      return s + (sale.salePrice - phone.buyingPrice);
    });
    final totalCredit = sales.sales
        .fold<double>(0, (s, sale) => s + sale.creditAmount);
    final stockValue = phones.availablePhones
        .fold<double>(0, (s, p) => s + p.buyingPrice);

    // Best selling brands
    final brandCount = <String, int>{};
    for (final sale in sales.sales) {
      final brand = sale.phoneBrand ?? 'Unknown';
      brandCount[brand] = (brandCount[brand] ?? 0) + 1;
    }
    final sortedBrands = brandCount.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // This month sales
    final now = DateTime.now();
    final thisMonthSales = sales.sales.where((s) {
      final d = DateTime.tryParse(s.saleDate);
      if (d == null) return false;
      return d.year == now.year && d.month == now.month;
    }).toList();
    final thisMonthRevenue =
        thisMonthSales.fold<double>(0, (s, sale) => s + sale.amountPaid);

    // Last 7 days sales grouped by day
    final last7Days = List.generate(7, (i) {
      final day = now.subtract(Duration(days: 6 - i));
      final daySales = sales.sales.where((s) {
        final d = DateTime.tryParse(s.saleDate);
        if (d == null) return false;
        return d.year == day.year &&
            d.month == day.month &&
            d.day == day.day;
      }).toList();
      return _DayData(
        label: DateFormat('E').format(day),
        count: daySales.length,
        revenue: daySales.fold(0, (s, sale) => s + sale.amountPaid),
      );
    });

    final maxRevenue = last7Days
        .map((d) => d.revenue)
        .fold<double>(0, (a, b) => a > b ? a : b);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Header ────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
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
                    Text('Reports',
                        style: AppTextStyles.title
                            .copyWith(color: Colors.white, fontSize: 20)),
                    const SizedBox(height: 2),
                    Text(
                      DateFormat('MMMM yyyy').format(now),
                      style: AppTextStyles.caption
                          .copyWith(color: Colors.white60),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Overview cards ────────────────────────
                    Text('Overview', style: AppTextStyles.subtitle),
                    const SizedBox(height: 12),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.45,
                      children: [
                        StatCard(
                          label: 'Total Sales',
                          value: '${sales.sales.length}',
                          icon: Icons.receipt_long_rounded,
                          color: AppColors.primary,
                        ),
                        StatCard(
                          label: 'Total Revenue',
                          value: '${currency.format(totalRevenue)} ETB',
                          icon: Icons.payments_rounded,
                          color: AppColors.success,
                        ),
                        StatCard(
                          label: 'Total Profit',
                          value: '${currency.format(totalProfit)} ETB',
                          icon: Icons.trending_up_rounded,
                          color: Colors.green,
                        ),
                        StatCard(
                          label: 'Credit Owed',
                          value: '${currency.format(totalCredit)} ETB',
                          icon: Icons.credit_card_rounded,
                          color: totalCredit > 0
                              ? AppColors.warning
                              : AppColors.success,
                        ),
                        StatCard(
                          label: 'Stock Value',
                          value: '${currency.format(stockValue)} ETB',
                          icon: Icons.inventory_2_rounded,
                          color: AppColors.primary,
                        ),
                        StatCard(
                          label: 'This Month',
                          value: '${currency.format(thisMonthRevenue)} ETB',
                          icon: Icons.calendar_month_rounded,
                          color: Colors.purple,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── Last 7 days chart ─────────────────────
                    Text('Last 7 Days', style: AppTextStyles.subtitle),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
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
                      child: Column(
                        children: [
                          // Bar chart
                          SizedBox(
                            height: 120,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceAround,
                              children: last7Days.map((day) {
                                final barHeight = maxRevenue > 0
                                    ? (day.revenue / maxRevenue) * 90
                                    : 0.0;
                                final isToday =
                                    day.label == DateFormat('E').format(now);
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    if (day.count > 0)
                                      Text('${day.count}',
                                          style: AppTextStyles.caption
                                              .copyWith(fontSize: 10)),
                                    const SizedBox(height: 4),
                                    Container(
                                      width: 32,
                                      height: barHeight.clamp(4, 90),
                                      decoration: BoxDecoration(
                                        color: isToday
                                            ? AppColors.primary
                                            : AppColors.primary
                                                .withOpacity(0.3),
                                        borderRadius:
                                            BorderRadius.circular(6),
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(day.label,
                                        style: AppTextStyles.caption
                                            .copyWith(
                                                fontSize: 11,
                                                fontWeight: isToday
                                                    ? FontWeight.bold
                                                    : FontWeight.normal,
                                                color: isToday
                                                    ? AppColors.primary
                                                    : AppColors.textGrey)),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                          const Divider(height: 20),
                          // Daily totals
                          ...last7Days.reversed
                              .where((d) => d.count > 0)
                              .take(3)
                              .map((day) => Padding(
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 4),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(day.label,
                                            style: AppTextStyles.body
                                                .copyWith(fontSize: 13)),
                                        Text(
                                          '${day.count} sale${day.count > 1 ? 's' : ''} • ${currency.format(day.revenue)} ETB',
                                          style: AppTextStyles.body
                                              .copyWith(
                                                  fontSize: 13,
                                                  color: AppColors.success),
                                        ),
                                      ],
                                    ),
                                  )),
                          if (last7Days.every((d) => d.count == 0))
                            Text('No sales this week',
                                style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── Best selling brands ───────────────────
                    Text('Best Selling Brands', style: AppTextStyles.subtitle),
                    const SizedBox(height: 12),
                    if (sortedBrands.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text('No sales yet',
                              style: AppTextStyles.caption),
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(16),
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
                        child: Column(
                          children: sortedBrands.take(5).toList().asMap().entries.map((entry) {
                            final index = entry.key;
                            final brand = entry.value;
                            final total = sortedBrands
                                .fold<int>(0, (s, e) => s + e.value);
                            final percent = total > 0
                                ? brand.value / total
                                : 0.0;
                            final colors = [
                              AppColors.primary,
                              AppColors.success,
                              Colors.orange,
                              Colors.purple,
                              Colors.teal,
                            ];
                            final color = colors[index % colors.length];

                            return Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Row(
                                        children: [
                                          Container(
                                            width: 10,
                                            height: 10,
                                            decoration: BoxDecoration(
                                              color: color,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Text(brand.key,
                                              style: AppTextStyles.body
                                                  .copyWith(fontSize: 13)),
                                        ],
                                      ),
                                      Text(
                                        '${brand.value} sold (${(percent * 100).toStringAsFixed(0)}%)',
                                        style: AppTextStyles.caption,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: percent,
                                      backgroundColor:
                                          color.withOpacity(0.12),
                                      valueColor:
                                          AlwaysStoppedAnimation(color),
                                      minHeight: 6,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 24),

                    // ── This month sales list ─────────────────
                    Text('This Month\'s Sales',
                        style: AppTextStyles.subtitle),
                    const SizedBox(height: 12),
                    if (thisMonthSales.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Center(
                          child: Text('No sales this month',
                              style: AppTextStyles.caption),
                        ),
                      )
                    else
                      ...thisMonthSales.map((sale) {
                        final date = DateTime.tryParse(sale.saleDate);
                        final formatted = date != null
                            ? DateFormat('dd MMM').format(date)
                            : '';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color:
                                      AppColors.success.withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.sell_rounded,
                                    color: AppColors.success, size: 16),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${sale.phoneBrand ?? ''} ${sale.phoneModel ?? ''}',
                                      style: AppTextStyles.body
                                          .copyWith(fontSize: 13),
                                    ),
                                    Text(
                                      '${sale.customerName ?? ''} • $formatted',
                                      style: AppTextStyles.caption,
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${currency.format(sale.salePrice)} ETB',
                                    style: AppTextStyles.body.copyWith(
                                      fontSize: 13,
                                      color: AppColors.success,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (sale.hasCredit)
                                    Text(
                                      'Credit: ${currency.format(sale.creditAmount)}',
                                      style: AppTextStyles.caption.copyWith(
                                          color: AppColors.warning),
                                    ),
                                ],
                              ),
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
}

class _DayData {
  final String label;
  final int count;
  final double revenue;
  _DayData(
      {required this.label, required this.count, required this.revenue});
}
