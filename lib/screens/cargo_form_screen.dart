import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../core/validators.dart';
import '../models/cargo_status.dart';
import '../providers/cargo_provider.dart';

class CargoFormScreen extends StatefulWidget {
  final String? cargoId;

  const CargoFormScreen({
    super.key,
    this.cargoId,
  });

  @override
  State<CargoFormScreen> createState() => _CargoFormScreenState();
}

class _CargoFormScreenState extends State<CargoFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _trackingCode = TextEditingController();
  final _description = TextEditingController();

  String? _error;
  String? _loadError;

  bool _isLoading = false;

  bool get _isEditing => widget.cargoId != null;

  @override
  void initState() {
    super.initState();

    if (_isEditing) {
      _isLoading = true;
      _loadCargo();
    }
  }

  Future<void> _loadCargo() async {
    try {
      final detail = await context
          .read<CargoProvider>()
          .getCargoDetail(widget.cargoId!);

      if (!mounted) return;

      if (detail.cargo.status != CargoStatus.registered) {
        throw Exception('Энэ ачааг засах боломжгүй');
      }

      _trackingCode.text = detail.cargo.trackingCode;
      _description.text = detail.cargo.description;
    } catch (e) {
      if (mounted) {
        _loadError = e.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _trackingCode.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _saveCargo() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<CargoProvider>();

    setState(() => _error = null);

    final bool success;

    if (_isEditing) {
      success = await provider.editCargo(
        widget.cargoId!,
        _trackingCode.text,
        _description.text,
      );
    } else {
      success = await provider.addCargo(
        _trackingCode.text,
        _description.text,
      );
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Ачаа амжилттай засагдлаа'
                : 'Ачаа амжилттай бүртгэгдлээ',
          ),
        ),
      );

      // Firebase uses the tracking code as its document ID.
      // Going to the list also handles tracking-code renames safely.
      context.go('/customer');
    } else {
      setState(() {
        _error = provider.actionError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cargo = context.watch<CargoProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Ачаа засах' : 'Ачаа нэмэх'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
              ? Center(child: Text(_loadError!))
              : SafeArea(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: AppTheme.lavender,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  _isEditing
                                      ? Icons.edit_outlined
                                      : Icons.inventory_2_outlined,
                                  color: AppTheme.primary,
                                  size: 60,
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  _isEditing
                                      ? 'Ачааны мэдээлэл засах'
                                      : 'Шинэ ачаа бүртгүүлэх',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.darkPurple,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 30),

                          TextFormField(
                            controller: _trackingCode,
                            enabled: !cargo.isSaving,
                            validator: Validators.trackingCode,
                            textCapitalization:
                                TextCapitalization.characters,
                            maxLength: 20,
                            decoration: const InputDecoration(
                              labelText: 'Трак код',
                              hintText: 'CN12345678',
                              prefixIcon: Icon(Icons.qr_code),
                              helperText: '8–20 латин үсэг, тоо',
                            ),
                          ),

                          const SizedBox(height: 16),

                          TextFormField(
                            controller: _description,
                            enabled: !cargo.isSaving,
                            validator: Validators.description,
                            maxLines: 4,
                            decoration: const InputDecoration(
                              labelText: 'Барааны тайлбар',
                              alignLabelWithHint: true,
                            ),
                          ),

                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(
                              _error!,
                              style: const TextStyle(color: Colors.red),
                            ),
                          ],

                          const SizedBox(height: 24),

                          FilledButton(
                            onPressed: cargo.isSaving
                                ? null
                                : _saveCargo,
                            child: cargo.isSaving
                                ? const CircularProgressIndicator()
                                : Text(
                                    _isEditing
                                        ? 'Өөрчлөлт хадгалах'
                                        : 'Ачаа бүртгэх',
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
    );
  }
}