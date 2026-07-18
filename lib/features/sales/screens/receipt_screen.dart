import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart' as share_plus;
import 'package:intl/intl.dart';
import '../../../core/providers/sales_provider.dart';
import '../../../core/providers/auth_provider.dart';

class ReceiptScreen extends StatelessWidget {
  final int saleId;
  const ReceiptScreen({super.key, required this.saleId});

  @override
  Widget build(BuildContext context) {
    final sales = context.watch<SalesProvider>().sales;
    final auth = context.watch<AuthProvider>();
    final sale = sales.firstWhere((s) => s.id == saleId,
        orElse: () => sales.first);
    final currency = NumberFormat('#,##0', 'en_US');
    final date = DateTime.tryParse(sale.saleDate);
    final formattedDate = date != null
        ? DateFormat('dd MMMM yyyy').format(date)
        : sale.saleDate;

    final warrantyText = sale.warrantyMonths > 0
        ? '${sale.warrantyMonths} month(s)'
        : 'No warranty';

    String receiptText = '''
============================
   ${auth.currentUser?.shopName ?? 'Phone Store'}
============================
Date:     $formattedDate
------------------------------
Device:   ${sale.phoneBrand ?? ''} ${sale.phoneModel ?? ''}
Customer: ${sale.customerName ?? ''}
Payment:  ${sale.paymentMethod.toUpperCase()}
Warranty: $warrantyText
------------------------------
TOTAL:    ${currency.format(sale.salePrice)} ETB
============================
Thank you for your purchase!
''';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Success icon
            const CircleAvatar(
              radius: 40,
              backgroundColor: Colors.green,
              child: Icon(Icons.check, color: Colors.white, size: 48),
            ),
            const SizedBox(height: 16),
            const Text('Sale Completed!',
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Receipt for ${sale.customerName ?? 'customer'}',
                style: TextStyle(color: Colors.grey[600])),
            const SizedBox(height: 24),

            // Receipt card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      auth.currentUser?.shopName ?? 'Phone Store',
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.bold),
                    ),
                    if (auth.currentUser?.shopPhone != null)
                      Text(auth.currentUser!.shopPhone!,
                          style: const TextStyle(color: Colors.grey)),
                    const Divider(height: 24),
                    _ReceiptRow('Date', formattedDate),
                    _ReceiptRow('Device',
                        '${sale.phoneBrand ?? ''} ${sale.phoneModel ?? ''}'),
                    _ReceiptRow('Customer', sale.customerName ?? ''),
                    _ReceiptRow('Payment', sale.paymentMethod.toUpperCase()),
                    _ReceiptRow('Warranty', warrantyText),
                    if (sale.notes != null) _ReceiptRow('Notes', sale.notes!),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('TOTAL',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold)),
                        Text(
                          '${currency.format(sale.salePrice)} ETB',
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Thank you for your purchase!',
                        style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Share button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => share_plus.Share.share(receiptText),
                icon: const Icon(Icons.share),
                label: const Text('Share Receipt (WhatsApp)',
                    style: TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => context.go('/home'),
                icon: const Icon(Icons.home),
                label: const Text('Back to Home'),
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  const _ReceiptRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
              width: 90,
              child: Text(label,
                  style: const TextStyle(color: Colors.grey))),
          Expanded(
              child: Text(value,
                  style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }
}
