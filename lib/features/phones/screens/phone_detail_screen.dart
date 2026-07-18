import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_colors.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/phone_provider.dart';

class PhoneDetailScreen extends StatelessWidget {
  final int phoneId;
  const PhoneDetailScreen({super.key, required this.phoneId});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PhoneProvider>();
    final phone = provider.getPhoneById(phoneId);
    final currency = NumberFormat('#,##0', 'en_US');

    if (phone == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Phone Detail')),
        body: const Center(child: Text('Phone not found')),
      );
    }

    Color statusColor;
    switch (phone.status) {
      case 'available':
        statusColor = Colors.green;
        break;
      case 'sold':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.orange;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('${phone.brand} ${phone.model}'),
        actions: [
          if (phone.status != 'sold')
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => context.push('/phones/$phoneId/edit'),
            ),
          PopupMenuButton(
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'history', child: Text('View History')),
              if (phone.status != 'sold')
                const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Colors.red))),
            ],
            onSelected: (value) async {
              if (value == 'history') {
                context.push('/phones/$phoneId/history');
              } else if (value == 'delete') {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: const Text('Delete Phone'),
                    content: const Text('Are you sure you want to delete this phone?'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
                    ],
                  ),
                );
                if (confirm == true && context.mounted) {
                  await context.read<PhoneProvider>().deletePhone(phoneId);
                  context.pop();
                }
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                phone.status.toUpperCase(),
                style: TextStyle(
                    color: statusColor, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 16),

            _InfoCard(title: 'Device Info', items: [
              _InfoItem('Brand', phone.brand),
              _InfoItem('Model', phone.model),
              if (phone.ram != null) _InfoItem('RAM', phone.ram!),
              if (phone.storage != null) _InfoItem('Storage', phone.storage!),
              if (phone.color != null) _InfoItem('Color', phone.color!),
            ]),

            if (phone.imei1 != null || phone.imei2 != null)
              _InfoCard(title: 'IMEI Numbers', items: [
                if (phone.imei1 != null) _InfoItem('IMEI 1', phone.imei1!),
                if (phone.imei2 != null) _InfoItem('IMEI 2', phone.imei2!),
              ]),

            _InfoCard(title: 'Pricing', items: [
              _InfoItem('Buying Price', '${currency.format(phone.buyingPrice)} ETB'),
              _InfoItem('Selling Price', '${currency.format(phone.sellingPrice)} ETB'),
              _InfoItem('Profit', '${currency.format(phone.profit)} ETB',
                  color: Colors.green),
            ]),

            if (phone.supplier != null || phone.notes != null)
              _InfoCard(title: 'Other Info', items: [
                if (phone.supplier != null) _InfoItem('Supplier', phone.supplier!),
                if (phone.notes != null) _InfoItem('Notes', phone.notes!),
              ]),

            const SizedBox(height: 16),

            // Action buttons
            if (phone.status == 'available') ...[
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () => context.push('/phones/$phoneId/sell'),
                  icon: const Icon(Icons.sell),
                  label: const Text('Record Sale', style: TextStyle(fontSize: 16)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => context.push('/phones/$phoneId/history'),
                icon: const Icon(Icons.history),
                label: const Text('View History'),
                style: OutlinedButton.styleFrom(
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

class _InfoItem {
  final String label;
  final String value;
  final Color? color;
  _InfoItem(this.label, this.value, {this.color});
}

class _InfoCard extends StatelessWidget {
  final String title;
  final List<_InfoItem> items;

  const _InfoCard({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    color: AppColors.primary)),
            const Divider(),
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                          width: 110,
                          child: Text(item.label,
                              style: const TextStyle(color: Colors.grey))),
                      Expanded(
                          child: Text(item.value,
                              style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  color: item.color))),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
