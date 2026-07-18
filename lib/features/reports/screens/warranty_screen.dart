import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/providers/sales_provider.dart';
import '../../../core/providers/phone_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

class WarrantyScreen extends StatelessWidget {
  const WarrantyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final sales = context.watch<SalesProvider>();
    final phones = context.watch<PhoneProvider>();
    final now = DateTime.now();

    // Build warranty list from sales that have warranty
    final warrantyItems = sales.sales.where((s) => s.warrantyMonths > 0).map((s) {
      final saleDate = DateTime.tryParse(s.saleDate);
      if (saleDate == null) return null;
      final expiryDate =
          DateTime(saleDate.year, saleDate.month + s.warrantyMonths, saleDate.day);
      final daysLeft = expiryDate.difference(now).inDays;
      return _WarrantyItem(
        saleId: s.id ?? 0,
        phoneName: '${s.phoneBrand ?? ''} ${s.phoneModel ?? ''}',
        customerName: s.customerName ?? '',
        expiryDate: expiryDate,
        daysLeft: daysLeft,
        warrantyMonths: s.warrantyMonths,
      );
    }).whereType<_WarrantyItem>().toList()
      ..sort((a, b) => a.daysLeft.compareTo(b.daysLeft));

    final expired = warrantyItems.where((w) => w.daysLeft < 0).toList();
    final expiringSoon =
        warrantyItems.where((w) => w.daysLeft >= 0 && w.daysLeft <= 30).toList();
    final active =
        warrantyItems.where((w) => w.daysLeft > 30).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Warranty Tracker')),
      body: warrantyItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.08),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.verified_user_rounded,
                        size: 52, color: AppColors.success),
                  ),
                  const SizedBox(height: 16),
                  Text('No warranties yet', style: AppTextStyles.subtitle),
                  const SizedBox(height: 6),
                  Text('Warranties appear after recording a sale',
                      style: AppTextStyles.caption),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (expired.isNotEmpty) ...[
                  _SectionHeader(
                    label: 'Expired (${expired.length})',
                    color: Colors.red,
                    icon: Icons.cancel_rounded,
                  ),
                  const SizedBox(height: 8),
                  ...expired.map((w) => _WarrantyCard(item: w)),
                  const SizedBox(height: 16),
                ],
                if (expiringSoon.isNotEmpty) ...[
                  _SectionHeader(
                    label: 'Expiring Soon (${expiringSoon.length})',
                    color: AppColors.warning,
                    icon: Icons.warning_amber_rounded,
                  ),
                  const SizedBox(height: 8),
                  ...expiringSoon.map((w) => _WarrantyCard(item: w)),
                  const SizedBox(height: 16),
                ],
                if (active.isNotEmpty) ...[
                  _SectionHeader(
                    label: 'Active (${active.length})',
                    color: AppColors.success,
                    icon: Icons.check_circle_rounded,
                  ),
                  const SizedBox(height: 8),
                  ...active.map((w) => _WarrantyCard(item: w)),
                ],
              ],
            ),
    );
  }
}

class _WarrantyItem {
  final int saleId;
  final String phoneName;
  final String customerName;
  final DateTime expiryDate;
  final int daysLeft;
  final int warrantyMonths;

  _WarrantyItem({
    required this.saleId,
    required this.phoneName,
    required this.customerName,
    required this.expiryDate,
    required this.daysLeft,
    required this.warrantyMonths,
  });
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _SectionHeader({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 18),
        const SizedBox(width: 6),
        Text(label,
            style: AppTextStyles.subtitle
                .copyWith(color: color, fontSize: 14)),
      ],
    );
  }
}

class _WarrantyCard extends StatelessWidget {
  final _WarrantyItem item;
  const _WarrantyCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('dd MMM yyyy').format(item.expiryDate);
    Color statusColor;
    String statusLabel;
    IconData statusIcon;

    if (item.daysLeft < 0) {
      statusColor = Colors.red;
      statusLabel = 'Expired ${item.daysLeft.abs()} days ago';
      statusIcon = Icons.cancel_rounded;
    } else if (item.daysLeft <= 30) {
      statusColor = AppColors.warning;
      statusLabel = '${item.daysLeft} days left';
      statusIcon = Icons.warning_amber_rounded;
    } else {
      statusColor = AppColors.success;
      statusLabel = '${item.daysLeft} days left';
      statusIcon = Icons.check_circle_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: statusColor.withOpacity(0.2),
          width: 1,
        ),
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
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.verified_user_rounded,
                color: statusColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.phoneName,
                    style: AppTextStyles.subtitle.copyWith(fontSize: 13)),
                const SizedBox(height: 2),
                Text(item.customerName,
                    style: AppTextStyles.caption),
                const SizedBox(height: 2),
                Text('Expires: $dateStr',
                    style: AppTextStyles.caption),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Icon(statusIcon, color: statusColor, size: 16),
              const SizedBox(height: 4),
              Text(
                statusLabel,
                style: AppTextStyles.caption.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
              Text(
                '${item.warrantyMonths}mo warranty',
                style: AppTextStyles.caption.copyWith(fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
