import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/phone_provider.dart';
import '../../../core/providers/sales_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../widgets/activity_card.dart';

class AllActivityScreen extends StatelessWidget {
  const AllActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final phones = context.watch<PhoneProvider>();
    final sales = context.watch<SalesProvider>();
    final currency = NumberFormat('#,##0', 'en_US');

    // Build combined sorted activity list
    final activities = [
      ...sales.sales.map((sale) => _Item(
            icon: Icons.sell_rounded,
            color: AppColors.success,
            title: '${sale.phoneBrand ?? ''} ${sale.phoneModel ?? ''} sold',
            description:
                'To ${sale.customerName ?? ''} • ${currency.format(sale.salePrice)} ETB',
            time: sale.saleDate,
          )),
      ...phones.phones.map((phone) => _Item(
            icon: Icons.add_circle_rounded,
            color: AppColors.primary,
            title: '${phone.brand} ${phone.model} added',
            description:
                '${phone.storage ?? ''} • ${currency.format(phone.sellingPrice)} ETB',
            time: phone.createdAt,
          )),
    ];
    activities.sort((a, b) => b.time.compareTo(a.time));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('All Activity')),
      body: activities.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inbox_rounded, size: 52, color: Colors.grey[300]),
                  const SizedBox(height: 8),
                  Text('No activity yet', style: AppTextStyles.caption),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: activities.length,
              itemBuilder: (context, index) {
                final a = activities[index];
                return ActivityCard(
                  icon: a.icon,
                  iconColor: a.color,
                  title: a.title,
                  description: a.description,
                  time: a.time,
                );
              },
            ),
    );
  }
}

class _Item {
  final IconData icon;
  final Color color;
  final String title;
  final String description;
  final String time;
  _Item({
    required this.icon,
    required this.color,
    required this.title,
    required this.description,
    required this.time,
  });
}
