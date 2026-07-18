import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [

              // ── Header ──────────────────────────────────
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
                child: Row(
                  children: [
                    // Avatar
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          (auth.currentUser?.name ?? 'U')[0].toUpperCase(),
                          style: AppTextStyles.heading
                              .copyWith(color: Colors.white, fontSize: 26),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            auth.currentUser?.name ?? '',
                            style: AppTextStyles.title
                                .copyWith(color: Colors.white),
                          ),
                          Text(
                            auth.currentUser?.shopName ?? '',
                            style: AppTextStyles.caption
                                .copyWith(color: Colors.white70),
                          ),
                          Text(
                            auth.currentUser?.email ?? '',
                            style: AppTextStyles.caption
                                .copyWith(color: Colors.white54, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // ── Shop settings ─────────────────────
                    Text('Shop', style: AppTextStyles.subtitle),
                    const SizedBox(height: 8),
                    _MenuCard(items: [
                      _MenuItem(
                        icon: Icons.store_rounded,
                        label: 'Shop Profile',
                        subtitle: auth.currentUser?.shopName ?? '',
                        color: AppColors.primary,
                        onTap: () => _editShop(context, auth),
                      ),
                      _MenuItem(
                        icon: Icons.verified_user_rounded,
                        label: 'Warranty Tracker',
                        subtitle: 'View all warranties',
                        color: Colors.orange,
                        onTap: () => context.push('/warranty'),
                      ),
                    ]),
                    const SizedBox(height: 16),

                    // ── Data ─────────────────────────────
                    Text('Data', style: AppTextStyles.subtitle),
                    const SizedBox(height: 8),
                    _MenuCard(items: [
                      _MenuItem(
                        icon: Icons.bar_chart_rounded,
                        label: 'Reports',
                        subtitle: 'Sales, profit and stock',
                        color: AppColors.success,
                        onTap: () {},
                      ),
                      _MenuItem(
                        icon: Icons.backup_rounded,
                        label: 'Backup Data',
                        subtitle: 'Coming soon',
                        color: Colors.purple,
                        onTap: () => _showComingSoon(context, 'Backup'),
                      ),
                      _MenuItem(
                        icon: Icons.download_rounded,
                        label: 'Export Data',
                        subtitle: 'Coming soon',
                        color: Colors.teal,
                        onTap: () => _showComingSoon(context, 'Export'),
                      ),
                    ]),
                    const SizedBox(height: 16),

                    // ── App ───────────────────────────────
                    Text('App', style: AppTextStyles.subtitle),
                    const SizedBox(height: 8),
                    _MenuCard(items: [
                      _MenuItem(
                        icon: Icons.language_rounded,
                        label: 'Language',
                        subtitle: 'English',
                        color: Colors.blue,
                        onTap: () => _showComingSoon(context, 'Amharic language'),
                      ),
                      _MenuItem(
                        icon: Icons.info_rounded,
                        label: 'About Toni',
                        subtitle: 'Version 1.0.0',
                        color: AppColors.primary,
                        onTap: () => _showAbout(context),
                      ),
                    ]),
                    const SizedBox(height: 16),

                    // ── Logout ────────────────────────────
                    _MenuCard(items: [
                      _MenuItem(
                        icon: Icons.logout_rounded,
                        label: 'Logout',
                        subtitle: 'Sign out of your account',
                        color: Colors.red,
                        onTap: () => _confirmLogout(context),
                        isDestructive: true,
                      ),
                    ]),
                    const SizedBox(height: 24),

                    // App version
                    Center(
                      child: Text(
                        'Toni Phone Store v1.0.0\nBuilt for Ethiopian phone shops',
                        style: AppTextStyles.caption.copyWith(fontSize: 11),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature — coming soon!'),
        backgroundColor: AppColors.primary,
      ),
    );
  }

  void _showAbout(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.phone_android,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Text('Toni', style: AppTextStyles.title),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Phone Store Manager', style: AppTextStyles.subtitle),
            const SizedBox(height: 8),
            Text('Version: 1.0.0', style: AppTextStyles.body),
            Text('Built for Ethiopian phone shops',
                style: AppTextStyles.caption),
            const SizedBox(height: 8),
            Text(
              'Replace your paper notebook with a smart digital system.',
              style: AppTextStyles.caption,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Logout', style: AppTextStyles.title),
        content: Text('Are you sure you want to logout?',
            style: AppTextStyles.body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Logout',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      context.read<AuthProvider>().logout();
      context.go('/login');
    }
  }

  void _editShop(BuildContext context, AuthProvider auth) {
    final nameCtrl =
        TextEditingController(text: auth.currentUser?.shopName ?? '');
    final addressCtrl =
        TextEditingController(text: auth.currentUser?.shopAddress ?? '');
    final phoneCtrl =
        TextEditingController(text: auth.currentUser?.shopPhone ?? '');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Edit Shop Info', style: AppTextStyles.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                  labelText: 'Shop Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: addressCtrl,
              decoration: const InputDecoration(
                  labelText: 'Address', border: OutlineInputBorder()),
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
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              await auth.updateShopInfo(
                shopName: nameCtrl.text.trim(),
                shopAddress: addressCtrl.text.trim(),
                shopPhone: phoneCtrl.text.trim(),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

// ── Menu Card ─────────────────────────────────────────────────────────────────
class _MenuCard extends StatelessWidget {
  final List<_MenuItem> items;
  const _MenuCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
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
        children: items.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          return Column(
            children: [
              ListTile(
                onTap: item.onTap,
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: item.color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(item.icon, color: item.color, size: 18),
                ),
                title: Text(
                  item.label,
                  style: AppTextStyles.body.copyWith(
                    fontWeight: FontWeight.w600,
                    color: item.isDestructive ? Colors.red : AppColors.textDark,
                  ),
                ),
                subtitle: Text(item.subtitle,
                    style: AppTextStyles.caption),
                trailing: const Icon(Icons.chevron_right,
                    color: AppColors.textGrey, size: 18),
              ),
              if (index < items.length - 1)
                const Divider(height: 1, indent: 56),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;
  final bool isDestructive;

  const _MenuItem({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
    this.isDestructive = false,
  });
}
