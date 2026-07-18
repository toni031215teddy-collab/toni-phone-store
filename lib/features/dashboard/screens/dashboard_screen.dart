import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/providers/phone_provider.dart';
import '../../../core/providers/sales_provider.dart';
import '../../../core/providers/customer_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../widgets/stat_card.dart';
import '../../../widgets/activity_card.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good Morning';
    if (h < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final phones = context.watch<PhoneProvider>();
    final sales = context.watch<SalesProvider>();
    final customers = context.watch<CustomerProvider>();
    final currency = NumberFormat('#,##0', 'en_US');
    final dateStr =
        DateFormat('EEEE, d MMMM yyyy').format(DateTime.now());

    final availableCount = phones.availablePhones.length;
    final soldCount = phones.soldPhones.length;
    final todayRevenue = sales.getTodayRevenue();
    final todaySales = sales.getTodaySales().length;

    // Warranty expiring soon count
    final now = DateTime.now();
    final expiringSoonCount = sales.sales.where((s) {
      if (s.warrantyMonths <= 0) return false;
      final saleDate = DateTime.tryParse(s.saleDate);
      if (saleDate == null) return false;
      final expiry = DateTime(
          saleDate.year, saleDate.month + s.warrantyMonths, saleDate.day);
      final daysLeft = expiry.difference(now).inDays;
      return daysLeft >= 0 && daysLeft <= 30;
    }).length;

    final totalProfit = sales.sales.fold<double>(0, (sum, s) {
      final phone = phones.getPhoneById(s.phoneId);
      if (phone == null) return sum;
      return sum + (s.salePrice - phone.buyingPrice);
    });
    final stockValue = phones.availablePhones
        .fold<double>(0, (sum, p) => sum + p.buyingPrice);
    final lowStock = availableCount < 5;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          onRefresh: () async {
            await phones.loadPhones();
            await sales.loadSales();
            await customers.loadCustomers();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // ── Header ──────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 32, 16, 40),
                  decoration: const BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.only(
                      bottomLeft: Radius.circular(32),
                      bottomRight: Radius.circular(32),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${_greeting()}, ${auth.currentUser?.name ?? ''} 👋',
                              style: AppTextStyles.title.copyWith(
                                  color: Colors.white, fontSize: 17),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              auth.currentUser?.shopName ?? 'Phone Store',
                              style: AppTextStyles.subtitle.copyWith(
                                  color: Colors.white70, fontSize: 14),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              dateStr,
                              style: AppTextStyles.caption
                                  .copyWith(color: Colors.white54),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout_rounded,
                            color: Colors.white60, size: 20),
                        onPressed: () {
                          context.read<AuthProvider>().logout();
                          context.go('/login');
                        },
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ── Stats ────────────────────────────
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
                            label: 'Total Phones',
                            value: '${phones.phones.length}',
                            icon: Icons.phone_android_rounded,
                            color: AppColors.primary,
                          ),
                          StatCard(
                            label: 'Phones Sold',
                            value: '$soldCount',
                            icon: Icons.check_circle_rounded,
                            color: AppColors.success,
                          ),
                          StatCard(
                            label: "Today's Revenue",
                            value: '${currency.format(todayRevenue)} ETB',
                            icon: Icons.payments_rounded,
                            color: Colors.purple,
                          ),
                          StatCard(
                            label: "Today's Sales",
                            value: '$todaySales',
                            icon: Icons.today_rounded,
                            color: Colors.orange,
                          ),
                          StatCard(
                            label: 'Total Profit',
                            value: '${currency.format(totalProfit)} ETB',
                            icon: Icons.trending_up_rounded,
                            color: AppColors.success,
                          ),
                          StatCard(
                            label: 'Stock Value',
                            value: '${currency.format(stockValue)} ETB',
                            icon: Icons.inventory_2_rounded,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // ── Warranty alert ───────────────────
                      if (expiringSoonCount > 0) ...[
                        GestureDetector(
                          onTap: () => context.push('/warranty'),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 12),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.orange.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.verified_user_rounded,
                                    color: Colors.orange, size: 20),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    '$expiringSoonCount warrant${expiringSoonCount == 1 ? 'y' : 'ies'} expiring within 30 days',
                                    style: AppTextStyles.body.copyWith(
                                      color: Colors.orange,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.chevron_right,
                                    color: Colors.orange, size: 18),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // ── Quick Actions ────────────────────
                      Text('Quick Actions', style: AppTextStyles.subtitle),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _QuickAction(
                            label: 'Add Phone',
                            icon: Icons.add_box_rounded,
                            color: AppColors.primary,
                            onTap: () => context.push('/phones/add'),
                          ),
                          const SizedBox(width: 10),
                          _QuickAction(
                            label: 'New Sale',
                            icon: Icons.sell_rounded,
                            color: AppColors.success,
                            onTap: () => context.push('/phones'),
                          ),
                          const SizedBox(width: 10),
                          _QuickAction(
                            label: 'Add Customer',
                            icon: Icons.person_add_rounded,
                            color: Colors.orange,
                            onTap: () => context.push('/customers/add'),
                          ),
                          const SizedBox(width: 10),
                          _QuickAction(
                            label: 'Search IMEI',
                            icon: Icons.manage_search_rounded,
                            color: Colors.purple,
                            onTap: () => context.push('/phones'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      // ── Recent Activity ──────────────────
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Recent Activity',
                              style: AppTextStyles.subtitle),
                          TextButton(
                            onPressed: () => context.push('/activity'),
                            child: Text('See all',
                                style: AppTextStyles.caption.copyWith(
                                    color: AppColors.primary)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      if (sales.sales.isEmpty && phones.phones.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 32),
                            child: Column(
                              children: [
                                Icon(Icons.inbox_rounded,
                                    size: 52,
                                    color: Colors.grey[300]),
                                const SizedBox(height: 8),
                                Text('No activity yet',
                                    style: AppTextStyles.caption),
                              ],
                            ),
                          ),
                        )
                      else ...[
                        // Build combined activity list sorted by time
                        ...() {
                          final activities = [
                            ...sales.sales.map((sale) => _ActivityData(
                                  icon: Icons.sell_rounded,
                                  color: AppColors.success,
                                  title: '${sale.phoneBrand ?? ''} ${sale.phoneModel ?? ''} sold',
                                  description: 'To ${sale.customerName ?? ''} • ${currency.format(sale.salePrice)} ETB',
                                  time: sale.saleDate,
                                )),
                            ...phones.phones.map((phone) => _ActivityData(
                                  icon: Icons.add_circle_rounded,
                                  color: AppColors.primary,
                                  title: '${phone.brand} ${phone.model} added',
                                  description: '${phone.storage ?? ''} • ${currency.format(phone.sellingPrice)} ETB',
                                  time: phone.createdAt,
                                )),
                          ];
                          activities.sort((a, b) => b.time.compareTo(a.time));
                          return activities.take(2).map((a) => ActivityCard(
                                icon: a.icon,
                                iconColor: a.color,
                                title: a.title,
                                description: a.description,
                                time: a.time,
                              ));
                        }(),
                      ],
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ── Quick Action Button ───────────────────────────────────────────────────────
class _QuickAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textDark,
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Activity Data helper ──────────────────────────────────────────────────────
class _ActivityData {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final String time;

  _ActivityData({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.time,
  });
}
