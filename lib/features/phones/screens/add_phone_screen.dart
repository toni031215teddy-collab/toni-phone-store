import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_colors.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/phone_provider.dart';
import '../../../core/models/phone_model.dart';

class AddPhoneScreen extends StatefulWidget {
  final int? phoneId;
  const AddPhoneScreen({super.key, this.phoneId});

  @override
  State<AddPhoneScreen> createState() => _AddPhoneScreenState();
}

class _AddPhoneScreenState extends State<AddPhoneScreen> {
  final _formKey = GlobalKey<FormState>();
  final _brandController = TextEditingController();
  final _modelController = TextEditingController();
  final _ramController = TextEditingController();
  final _storageController = TextEditingController();
  final _colorController = TextEditingController();
  final _imei1Controller = TextEditingController();
  final _imei2Controller = TextEditingController();
  final _buyingPriceController = TextEditingController();
  final _sellingPriceController = TextEditingController();
  final _supplierController = TextEditingController();
  final _notesController = TextEditingController();
  bool _isLoading = false;
  bool get _isEditing => widget.phoneId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadPhone());
    }
  }

  void _loadPhone() {
    final phone =
        context.read<PhoneProvider>().getPhoneById(widget.phoneId!);
    if (phone == null) return;
    _brandController.text = phone.brand;
    _modelController.text = phone.model;
    _ramController.text = phone.ram ?? '';
    _storageController.text = phone.storage ?? '';
    _colorController.text = phone.color ?? '';
    _imei1Controller.text = phone.imei1 ?? '';
    _imei2Controller.text = phone.imei2 ?? '';
    _buyingPriceController.text = phone.buyingPrice.toString();
    _sellingPriceController.text = phone.sellingPrice.toString();
    _supplierController.text = phone.supplier ?? '';
    _notesController.text = phone.notes ?? '';
  }

  @override
  void dispose() {
    _brandController.dispose();
    _modelController.dispose();
    _ramController.dispose();
    _storageController.dispose();
    _colorController.dispose();
    _imei1Controller.dispose();
    _imei2Controller.dispose();
    _buyingPriceController.dispose();
    _sellingPriceController.dispose();
    _supplierController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final phone = PhoneModel(
      id: widget.phoneId,
      brand: _brandController.text.trim(),
      model: _modelController.text.trim(),
      ram: _ramController.text.trim().isEmpty ? null : _ramController.text.trim(),
      storage: _storageController.text.trim().isEmpty ? null : _storageController.text.trim(),
      color: _colorController.text.trim().isEmpty ? null : _colorController.text.trim(),
      imei1: _imei1Controller.text.trim().isEmpty ? null : _imei1Controller.text.trim(),
      imei2: _imei2Controller.text.trim().isEmpty ? null : _imei2Controller.text.trim(),
      buyingPrice: double.parse(_buyingPriceController.text),
      sellingPrice: double.parse(_sellingPriceController.text),
      supplier: _supplierController.text.trim().isEmpty ? null : _supplierController.text.trim(),
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      dateReceived: DateTime.now().toIso8601String(),
      createdAt: DateTime.now().toIso8601String(),
    );

    final provider = context.read<PhoneProvider>();
    if (_isEditing) {
      await provider.updatePhone(phone);
    } else {
      await provider.addPhone(phone);
    }

    setState(() => _isLoading = false);
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Phone' : 'Add Phone'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _sectionTitle('Basic Info'),
            _field(_brandController, 'Brand *', 'e.g. Samsung, iPhone',
                Icons.business, required: true),
            _field(_modelController, 'Model *', 'e.g. A15, 14 Pro',
                Icons.phone_android, required: true),
            Row(children: [
              Expanded(child: _field(_ramController, 'RAM', 'e.g. 4GB', Icons.memory)),
              const SizedBox(width: 12),
              Expanded(child: _field(_storageController, 'Storage', 'e.g. 128GB', Icons.sd_storage)),
            ]),
            _field(_colorController, 'Color', 'e.g. Black', Icons.color_lens),
            const SizedBox(height: 16),
            _sectionTitle('IMEI Numbers'),
            _field(_imei1Controller, 'IMEI 1', '15-digit number', Icons.pin),
            _field(_imei2Controller, 'IMEI 2 (optional)', '15-digit number', Icons.pin),
            const SizedBox(height: 16),
            _sectionTitle('Pricing'),
            _field(_buyingPriceController, 'Buying Price (ETB) *', '0',
                Icons.arrow_downward,
                required: true, numeric: true),
            _field(_sellingPriceController, 'Selling Price (ETB) *', '0',
                Icons.arrow_upward,
                required: true, numeric: true),
            const SizedBox(height: 16),
            _sectionTitle('Other Info'),
            _field(_supplierController, 'Supplier', 'Who sold you this phone?',
                Icons.store),
            _field(_notesController, 'Notes', 'Any additional notes',
                Icons.notes, maxLines: 3),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_isEditing ? 'Update Phone' : 'Add Phone',
                        style: const TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(title,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
      );

  Widget _field(
    TextEditingController controller,
    String label,
    String hint,
    IconData icon, {
    bool required = false,
    bool numeric = false,
    int maxLines = 1,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: numeric ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Icon(icon),
            border: const OutlineInputBorder(),
          ),
          validator: required
              ? (v) => v == null || v.isEmpty ? 'This field is required' : null
              : null,
        ),
      );
}
