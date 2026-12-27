import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../core/app_mode.dart';
import '../core/theme.dart';
import '../core/validators.dart';
import '../providers/auth_provider.dart';

class AuthForm extends StatefulWidget {
  final bool isRegister;

  const AuthForm({super.key, required this.isRegister});

  @override
  State<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends State<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  bool _obscurePassword = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _changeMode(DataMode mode) async {
    final auth = context.read<AuthProvider>();
    if (auth.mode == mode) return;
    final success = await auth.selectMode(mode);
    if (!mounted) return;
    setState(() {
      _error = success ? null : auth.error;
      if (success) {
        _password.clear();
        _confirmPassword.clear();
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final auth = context.read<AuthProvider>();
    setState(() => _error = null);

    final success = widget.isRegister
        ? await auth.register(_name.text, _phone.text, _password.text)
        : await auth.login(_phone.text, _password.text);

    if (!mounted) return;
    if (!success) setState(() => _error = auth.error);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isRegister = widget.isRegister;
    final local = auth.mode == DataMode.local;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppTheme.darkPurple, AppTheme.primary],
                        ),
                        borderRadius: BorderRadius.circular(26),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.local_shipping_outlined,
                              color: Colors.white,
                              size: 34,
                            ),
                          ),
                          const SizedBox(width: 16),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'CargoFlow',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 27,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Ачаагаа хялбар хянах',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 26),
                    Text(
                      isRegister ? 'Бүртгүүлэх' : 'Нэвтрэх',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Өгөгдлийн горим',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ChoiceChip(
                          label: const Text('Local (SQLite)'),
                          avatar: const Icon(Icons.storage, size: 17),
                          selected: local,
                          selectedColor: AppTheme.lavender,
                          onSelected: auth.isLoading
                              ? null
                              : (_) => _changeMode(DataMode.local),
                        ),
                        ChoiceChip(
                          label: const Text('Firebase'),
                          avatar: const Icon(Icons.cloud_outlined, size: 17),
                          selected: !local,
                          selectedColor: AppTheme.lavender,
                          onSelected: auth.isLoading || !AppMode.firebaseAvailable
                              ? null
                              : (_) => _changeMode(DataMode.firebase),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      local
                          ? (AppMode.firebaseAvailable
                              ? 'Төхөөрөмж дээрх SQLite өгөгдөл. Интернэт шаардахгүй.'
                              : 'Firebase тохиргоо байхгүй. Local горим ашиглана уу.')
                          : 'Firebase онлайн өгөгдөл болон SQLite cache.',
                      style: const TextStyle(
                        color: Colors.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (isRegister) ...[
                      TextFormField(
                        enabled: !auth.isLoading,
                        controller: _name,
                        validator: Validators.name,
                        decoration: const InputDecoration(
                          labelText: 'Нэр',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      enabled: !auth.isLoading,
                      controller: _phone,
                      validator: Validators.phone,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        labelText: 'Утасны дугаар',
                        prefixIcon: Icon(Icons.phone_outlined),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      enabled: !auth.isLoading,
                      controller: _password,
                      validator: Validators.password,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Нууц үг',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                    ),
                    if (isRegister) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        enabled: !auth.isLoading,
                        controller: _confirmPassword,
                        obscureText: _obscurePassword,
                        validator: (value) => value != _password.text
                            ? 'Нууц үг таарахгүй байна.'
                            : null,
                        decoration: const InputDecoration(
                          labelText: 'Нууц үг баталгаажуулах',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                      ),
                    ],
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _error!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: auth.isLoading ? null : _submit,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: auth.isLoading
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(isRegister ? 'Бүртгүүлэх' : 'Нэвтрэх'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: auth.isLoading
                          ? null
                          : () => context.go(
                                isRegister ? '/login' : '/register',
                              ),
                      child: Text(
                        isRegister
                            ? 'Бүртгэлтэй юу? Нэвтрэх'
                            : 'Бүртгэлгүй юу? Бүртгүүлэх',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
