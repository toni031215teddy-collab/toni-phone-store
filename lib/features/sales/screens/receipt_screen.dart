import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart' as share_plus;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import '../../../core/providers/sales_provider.dart';
import '../../../core/providers/auth_provider.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';

class ReceiptScreen extends StatelessWidget {
  final int saleId;
  const ReceiptScreen({super.key, required this.saleId});

  @override
  Widget build(BuildContext context) {
    final salesList = context.watch<SalesProvider>().sales;
    final auth = context.watch<AuthProvider>();

    if (salesList.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final sale = salesList.firstWhere(
      (s) => s.id == saleId,
      orElse: () => salesList.first,
    );

    final currency = NumberFormat('#,##0', 'en_US');
    final date = DateTime.tryParse(sale.saleDate);
    final formattedDate =
        date != null ? DateFormat('dd MMMM yyyy').format(date) : sale.saleDate;
    final warrantyText = sale.warrantyMonths > 0
        ? '${sale.warrantyMonths} month(s)'
        : 'No warranty';
    final shopName = auth.currentUser?.shopName ?? 'Phone Store';
    final shopPhone = auth.currentUser?.shopPhone ?? '';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Receipt'),
        automaticallyImplyLeading: false,
        actions: [
          TextButton.icon(
            onPressed: () => context.go('/home'),
            icon: const Icon(Icons.home, color: Colors.white, size: 18),
            label: const Text('Home',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [

            // ── Success icon ──────────────────────────────
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(
                color: AppColors.success,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_rounded,
                  color: Colors.white, size: 48),
            ),
            const SizedBox(height: 12),
            Text('Sale Completed!',
                style:
                    AppTextStyles.title.copyWith(color: AppColors.success)),
            Text('Receipt for ${sale.customerName ?? 'customer'}',
                style: AppTextStyles.caption),
            const SizedBox(height: 24),

            // ── Receipt card ──────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Shop header
                  Text(shopName,
                      style: AppTextStyles.title
                          .copyWith(color: AppColors.primary)),
                  if (shopPhone.isNotEmpty)
                    Text(shopPhone, style: AppTextStyles.caption),
                  const SizedBox(height: 16),
                  Container(
                    height: 1,
                    color: AppColors.background,
                  ),
                  const SizedBox(height: 16),

                  // Receipt details
                  _ReceiptRow('Date', formattedDate),
                  _ReceiptRow('Device',
                      '${sale.phoneBrand ?? ''} ${sale.phoneModel ?? ''}'),
                  _ReceiptRow('Customer', sale.customerName ?? ''),
                  _ReceiptRow('Payment',
                      sale.paymentMethod.toUpperCase()),
                  _ReceiptRow('Warranty', warrantyText),
                  if (sale.hasCredit) ...[
                    _ReceiptRow('Amount Paid',
                        '${currency.format(sale.amountPaid)} ETB',
                        color: AppColors.success),
                    _ReceiptRow('Credit Remaining',
                        '${currency.format(sale.creditAmount)} ETB',
                        color: AppColors.warning),
                  ],
                  if (sale.notes != null)
                    _ReceiptRow('Notes', sale.notes!),

                  const SizedBox(height: 16),
                  Container(height: 1, color: AppColors.background),
                  const SizedBox(height: 16),

                  // Total
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('TOTAL',
                          style: AppTextStyles.title
                              .copyWith(fontSize: 16)),
                      Text(
                        '${currency.format(sale.salePrice)} ETB',
                        style: AppTextStyles.title.copyWith(
                          fontSize: 18,
                          color: AppColors.success,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Thank you for your purchase!',
                      style: AppTextStyles.caption),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ── Share as text (WhatsApp) ───────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () => _shareText(sale, shopName, shopPhone,
                    currency, formattedDate, warrantyText),
                icon: const Icon(Icons.share_rounded),
                label: Text('Share via WhatsApp',
                    style: AppTextStyles.buttonText),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Share as PDF ──────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: () async => _sharePdf(
                    context,
                    sale,
                    shopName,
                    shopPhone,
                    currency,
                    formattedDate,
                    warrantyText),
                icon: const Icon(Icons.picture_as_pdf_rounded),
                label: Text('Share as PDF',
                    style: AppTextStyles.buttonText),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Back home ────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: () => context.go('/home'),
                icon: const Icon(Icons.home_rounded),
                label: const Text('Back to Home'),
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

  // ── Share as text ─────────────────────────────────────────────────────────
  void _shareText(sale, String shopName, String shopPhone,
      NumberFormat currency, String formattedDate, String warrantyText) {
    final text = '''
$shopName${shopPhone.isNotEmpty ? '\n📞 $shopPhone' : ''}
━━━━━━━━━━━━━━━━━━━━
📅 Date:     $formattedDate
📱 Device:   ${sale.phoneBrand ?? ''} ${sale.phoneModel ?? ''}
👤 Customer: ${sale.customerName ?? ''}
💳 Payment:  ${sale.paymentMethod.toUpperCase()}
🛡 Warranty: $warrantyText
${sale.hasCredit ? '✅ Paid:     ${currency.format(sale.amountPaid)} ETB\n⚠️ Credit:   ${currency.format(sale.creditAmount)} ETB\n' : ''}━━━━━━━━━━━━━━━━━━━━
💰 TOTAL: ${currency.format(sale.salePrice)} ETB
━━━━━━━━━━━━━━━━━━━━
Thank you for your purchase! 🙏
''';
    share_plus.Share.share(text);
  }

  // ── Share as PDF ──────────────────────────────────────────────────────────
  Future<void> _sharePdf(
    BuildContext context,
    sale,
    String shopName,
    String shopPhone,
    NumberFormat currency,
    String formattedDate,
    String warrantyText,
  ) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context ctx) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Header
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(shopName,
                        style: pw.TextStyle(
                            fontSize: 20,
                            fontWeight: pw.FontWeight.bold)),
                    if (shopPhone.isNotEmpty)
                      pw.Text(shopPhone,
                          style: const pw.TextStyle(fontSize: 12)),
                  ],
                ),
              ),
              pw.SizedBox(height: 16),
              pw.Divider(),
              pw.SizedBox(height: 12),

              // Details
              _pdfRow('Date', formattedDate),
              _pdfRow('Device',
                  '${sale.phoneBrand ?? ''} ${sale.phoneModel ?? ''}'),
              _pdfRow('Customer', sale.customerName ?? ''),
              _pdfRow('Payment', sale.paymentMethod.toUpperCase()),
              _pdfRow('Warranty', warrantyText),
              if (sale.hasCredit) ...[
                _pdfRow('Amount Paid',
                    '${currency.format(sale.amountPaid)} ETB'),
                _pdfRow('Credit Remaining',
                    '${currency.format(sale.creditAmount)} ETB'),
              ],

              pw.SizedBox(height: 12),
              pw.Divider(),
              pw.SizedBox(height: 12),

              // Total
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text('TOTAL',
                      style: pw.TextStyle(
                          fontSize: 16,
                          fontWeight: pw.FontWeight.bold)),
                  pw.Text(
                    '${currency.format(sale.salePrice)} ETB',
                    style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold),
                  ),
                ],
              ),
              pw.SizedBox(height: 24),
              pw.Center(
                child: pw.Text('Thank you for your purchase!',
                    style: const pw.TextStyle(fontSize: 12)),
              ),
            ],
          );
        },
      ),
    );

    final bytes = await pdf.save();

    try {
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/receipt_${sale.id}.pdf');
      await file.writeAsBytes(bytes);
      await share_plus.Share.shareXFiles(
        [share_plus.XFile(file.path)],
        text: 'Receipt from $shopName',
      );
    } catch (e) {
      // Fallback to print preview
      await Printing.layoutPdf(onLayout: (_) async => bytes);
    }
  }

  pw.Widget _pdfRow(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 4),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 100,
            child: pw.Text(label,
                style: const pw.TextStyle(color: PdfColors.grey700)),
          ),
          pw.Expanded(
            child: pw.Text(value,
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _ReceiptRow(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: AppTextStyles.caption),
          ),
          Expanded(
            child: Text(
              value,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w500,
                color: color,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
