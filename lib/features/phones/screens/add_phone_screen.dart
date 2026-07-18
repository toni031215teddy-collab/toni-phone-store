import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../../core/providers/phone_provider.dart';
import '../../../core/models/phone_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/text_styles.dart';
import '../../../core/constants/phone_brands.dart';

class AddPhoneScreen extends StatefulWidget {
  final int? phoneId;
  const AddPhoneScreen({super.key, this.phoneId});

  @override
  State<AddPhoneScreen> createState() => _AddPhoneScreenState();
}

class _AddPhoneScreenState extends State<AddPhoneScreen> {
  final _formKey = GlobalKey<FormState>();

  // Dropdown values
  String? _selectedBrand;
  String? _selectedRam;
  String? _selectedStorage;

  // Text controllers
  final _modelController = TextEditingController();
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
    setState(() {
      _selectedBrand = PhoneBrands.brands.contains(phone.brand)
          ? phone.brand
          : 'Other';
      _selectedRam = PhoneBrands.ramOptions.contains(phone.ram)
          ? phone.ram
          : null;
      _selectedStorage = PhoneBrands.storageOptions.contains(phone.storage)
          ? phone.storage
          : null;
    });
    _modelController.text = phone.model;
    _colorController.text = phone.color ?? '';
    _imei1Controller.text = phone.imei1 ?? '';
    _imei2Controller.text = phone.imei2 ?? '';
    _buyingPriceController.text = phone.buyingPrice.toStringAsFixed(0);
    _sellingPriceController.text = phone.sellingPrice.toStringAsFixed(0);
    _supplierController.text = phone.supplier ?? '';
    _notesController.text = phone.notes ?? '';
  }

  @override
  void dispose() {
    _modelController.dispose();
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
      brand: _selectedBrand ?? '',
      model: _modelController.text.trim(),
      ram: _selectedRam,
      storage: _selectedStorage,
      color: _colorController.text.trim().isEmpty
          ? null
          : _colorController.text.trim(),
      imei1: _imei1Controller.text.trim().isEmpty
          ? null
          : _imei1Controller.text.trim(),
      imei2: _imei2Controller.text.trim().isEmpty
          ? null
          : _imei2Controller.text.trim(),
      buyingPrice: double.parse(_buyingPriceController.text),
      sellingPrice: double.parse(_sellingPriceController.text),
      supplier: _supplierController.text.trim().isEmpty
          ? null
          : _supplierController.text.trim(),
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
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
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Phone' : 'Add Phone'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [

            // ── Basic Info ──────────────────────────────────
            _sectionTitle('Basic Info'),

            // Brand dropdown
            DropdownButtonFormField<String>(
              value: _selectedBrand,
              hint: Text('Select Brand *',
                  style: AppTextStyles.caption),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.business_rounded),
                border: OutlineInputBorder(),
              ),
              items: PhoneBrands.brands
                  .map((b) => DropdownMenuItem(value: b, child: Text(b)))
                  .toList(),
              onChanged: (v) => setState(() => _selectedBrand = v),
              validator: (v) =>
                  v == null ? 'Please select a brand' : null,
            ),
            const SizedBox(height: 12),

            // Model
            _textField(_modelController, 'Model *', 'e.g. A15, 14 Pro',
                Icons.phone_android_rounded,
                required: true),

            // RAM + Storage dropdowns
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedRam,
                    hint: Text('RAM', style: AppTextStyles.caption),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.memory_rounded),
                      border: OutlineInputBorder(),
                    ),
                    items: PhoneBrands.ramOptions
                        .map((r) =>
                            DropdownMenuItem(value: r, child: Text(r)))
                        .toList(),
                    onChanged: (v) => setState(() => _selectedRam = v),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _selectedStorage,
                    hint: Text('Storage', style: AppTextStyles.caption),
                    decoration: const InputDecoration(
                      prefixIcon: Icon(Icons.sd_storage_rounded),
                      border: OutlineInputBorder(),
                    ),
                    items: PhoneBrands.storageOptions
                        .map((s) =>
                            DropdownMenuItem(value: s, child: Text(s)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _selectedStorage = v),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            _textField(_colorController, 'Color', 'e.g. Black, Gold',
                Icons.color_lens_rounded),

            // ── IMEI ────────────────────────────────────────
            _sectionTitle('IMEI Numbers'),
            _textField(
                _imei1Controller, 'IMEI 1', '15-digit number', Icons.pin),
            _textField(_imei2Controller, 'IMEI 2 (optional)',
                '15-digit number', Icons.pin),

            // ── Pricing ─────────────────────────────────────
            _sectionTitle('Pricing'),
            _textField(
              _buyingPriceController,
              'Buying Price (ETB) *',
              '0',
              Icons.arrow_downward_rounded,
              required: true,
              numeric: true,
            ),
            _textField(
              _sellingPriceController,
              'Selling Price (ETB) *',
              '0',
              Icons.arrow_upward_rounded,
              required: true,
              numeric: true,
            ),

            // ── Other ────────────────────────────────────────
            _sectionTitle('Other Info'),
            _textField(_supplierController, 'Supplier',
                'Who sold you this phone?', Icons.store_rounded),
            _textField(_notesController, 'Notes',
                'Any additional notes', Icons.notes_rounded,
                maxLines: 3),

            const SizedBox(height: 24),

            // Save button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _save,
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _isEditing ? 'Update Phone' : 'Add Phone',
                        style: AppTextStyles.buttonText,
                      ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 12),
        child: Text(
          title,
          style: AppTextStyles.subtitle.copyWith(
            color: AppColors.primary,
            fontSize: 14,
          ),
        ),
      );

  Widget _textField(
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
          keyboardType:
              numeric ? TextInputType.number : TextInputType.text,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Icon(icon),
            border: const OutlineInputBorder(),
          ),
          validator: required
              ? (v) => v == null || v.isEmpty
                  ? 'This field is required'
                  : null
              : null,
        ),
      );
}
