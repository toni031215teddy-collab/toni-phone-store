import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/phone_provider.dart';
import '../../../core/models/phone_model.dart';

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
    return list.where((p) =>
        p.brand.toLowerCase().contains(q) ||
        p.model.toLowerCase().contains(q) ||
        (p.imei1?.toLowerCase().contains(q) ?? false)).toList();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'sold':
        return Colors.red;
      case 'reserved':
        return Colors.orange;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PhoneProvider>();
    final all = _filtered(provider.phones);
    final available = _filtered(provider.availablePhones);
    final sold = _filtered(provider.soldPhones);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Phones'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(100),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by brand, model or IMEI...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onChanged: (v) => setState(() => _search = v),
                ),
              ),
              TabBar(
                controller: _tabController,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                indicatorColor: Colors.white,
                indicatorWeight: 3,
                tabs: [
                  Tab(text: 'All (${all.length})'),
                  Tab(text: 'Available (${available.length})'),
                  Tab(text: 'Sold (${sold.length})'),
                ],
              ),
            ],
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _PhoneListView(phones: all, statusColor: _statusColor),
          _PhoneListView(phones: available, statusColor: _statusColor),
          _PhoneListView(phones: sold, statusColor: _statusColor),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/phones/add'),
        icon: const Icon(Icons.add),
        label: const Text('Add Phone'),
      ),
    );
  }
}

class _PhoneListView extends StatelessWidget {
  final List<PhoneModel> phones;
  final Color Function(String) statusColor;

  const _PhoneListView({required this.phones, required this.statusColor});

  @override
  Widget build(BuildContext context) {
    if (phones.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.phone_android, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text('No phones found', style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: phones.length,
      itemBuilder: (context, index) {
        final phone = phones[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            onTap: () => context.push('/phones/${phone.id}'),
            leading: CircleAvatar(
              backgroundColor:
                  statusColor(phone.status).withOpacity(0.15),
              child: Icon(Icons.phone_android,
                  color: statusColor(phone.status)),
            ),
            title: Text('${phone.brand} ${phone.model}',
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (phone.imei1 != null && phone.imei1!.isNotEmpty)
                  Text('IMEI: ${phone.imei1}',
                      style: const TextStyle(fontSize: 12)),
                Text(
                    '${phone.storage ?? ''} ${phone.ram != null ? '• ${phone.ram} RAM' : ''}',
                    style: const TextStyle(fontSize: 12)),
              ],
            ),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${phone.sellingPrice.toStringAsFixed(0)} ETB',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: statusColor(phone.status).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    phone.status,
                    style: TextStyle(
                        color: statusColor(phone.status), fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
