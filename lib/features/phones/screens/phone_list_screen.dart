import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/phone_provider.dart';
import '../../../core/models/phone_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

class PhoneListScreen extends StatefulWidget {
  const PhoneListScreen({super.key});

  @override
  State<PhoneListScreen> createState() => _PhoneListScreenState();
}

class _PhoneListScreenState extends State<PhoneListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<PhoneModel> _filtered(List<PhoneModel> list) {
    if (_search.isEmpty) return list;
    final q = _search.toLowerCase();
    return list
        .where((p) =>
            p.brand.toLowerCase().contains(q) ||
            p.model.toLowerCase().contains(q) ||
            (p.imei1?.toLowerCase().contains(q) ?? false) ||
            (p.imei2?.toLowerCase().contains(q) ?? false))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PhoneProvider>();
    final all = _filtered(provider.phones);
    final available = _filtered(provider.availablePhones);
    final sold = _filtered(provider.soldPhones);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [

            // ── Header ──────────────────────────────────────
            Container(
              width: double.infinity,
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
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Phones',
                                style: AppTextStyles.title
                                    .copyWith(color: Colors.white, fontSize: 20)),
                            Text(
                              '${provider.phones.length} total • ${provider.availablePhones.length} available',
                              style: AppTextStyles.caption
                                  .copyWith(color: Colors.white60),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Search bar
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Search brand, model or IMEI...',
                        hintStyle:
                            AppTextStyles.caption.copyWith(color: Colors.grey),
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
                  ),
                  const SizedBox(height: 12),

                  // Tabs
                  TabBar(
                    controller: _tabController,
                    labelColor: Colors.white,
                    unselectedLabelColor: Colors.white54,
                    indicatorColor: Colors.white,
                    indicatorWeight: 3,
                    labelStyle: AppTextStyles.body
                        .copyWith(fontWeight: FontWeight.w600, fontSize: 13),
                    unselectedLabelStyle:
                        AppTextStyles.body.copyWith(fontSize: 13),
                    tabs: [
                      Tab(text: 'All (${all.length})'),
                      Tab(text: 'Available (${available.length})'),
                      Tab(text: 'Sold (${sold.length})'),
                    ],
                  ),
                ],
              ),
            ),

            // ── Phone list ───────────────────────────────────
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _PhoneListView(phones: all),
                  _PhoneListView(phones: available),
                  _PhoneListView(phones: sold),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/phones/add'),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text('Add Phone',
            style: AppTextStyles.body.copyWith(
                color: Colors.white, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

// ── Phone List View ───────────────────────────────────────────────────────────
class _PhoneListView extends StatelessWidget {
  final List<PhoneModel> phones;
  const _PhoneListView({required this.phones});

  Color _statusColor(String status) {
    switch (status) {
      case 'available':
        return AppColors.success;
      case 'sold':
        return Colors.red;
      case 'reserved':
        return AppColors.warning;
      case 'repair':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _brandIcon(String brand) {
    switch (brand.toLowerCase()) {
      case 'iphone':
      case 'apple':
        return Icons.apple;
      default:
        return Icons.phone_android_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (phones.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.phone_android_rounded,
                  size: 48, color: AppColors.primary),
            ),
            const SizedBox(height: 16),
            Text('No phones found', style: AppTextStyles.subtitle),
            const SizedBox(height: 6),
            Text('Add your first phone below',
                style: AppTextStyles.caption),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: phones.length,
      itemBuilder: (context, index) {
        final phone = phones[index];
        final statusColor = _statusColor(phone.status);

        return GestureDetector(
          onTap: () => context.push('/phones/${phone.id}'),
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
                // Phone icon/image
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _brandIcon(phone.brand),
                    color: statusColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),

                // Phone info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${phone.brand} ${phone.model}',
                        style: AppTextStyles.subtitle.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          if (phone.storage != null) ...[
                            _Tag(phone.storage!),
                            const SizedBox(width: 4),
                          ],
                          if (phone.ram != null) ...[
                            _Tag(phone.ram!),
                            const SizedBox(width: 4),
                          ],
                          if (phone.color != null)
                            _Tag(phone.color!),
                        ],
                      ),
                      if (phone.imei1 != null &&
                          phone.imei1!.isNotEmpty) ...[
                        const SizedBox(height: 3),
                        Text(
                          'IMEI: ${phone.imei1}',
                          style: AppTextStyles.caption
                              .copyWith(fontSize: 10),
                        ),
                      ],
                    ],
                  ),
                ),

                // Price + status
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${phone.sellingPrice.toStringAsFixed(0)} ETB',
                      style: AppTextStyles.subtitle.copyWith(
                          fontSize: 13, color: AppColors.textDark),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: statusColor.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        phone.status,
                        style: AppTextStyles.caption.copyWith(
                          color: statusColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right,
                    color: Colors.grey[300], size: 18),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Small tag widget ──────────────────────────────────────────────────────────
class _Tag extends StatelessWidget {
  final String label;
  const _Tag(this.label);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: AppTextStyles.caption.copyWith(fontSize: 10),
      ),
    );
  }
}
