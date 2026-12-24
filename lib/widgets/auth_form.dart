import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../core/theme.dart';
import '../core/validators.dart';
import '../providers/auth_provider.dart';

class AuthForm extends StatefulWidget {
  final bool isRegister;

  const AuthForm({
    super.key,
    required this.isRegister,
  });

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

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final auth = context.read<AuthProvider>();

    setState(() => _error = null);

    final bool success;

    if (widget.isRegister) {
      success = await auth.register(
        _name.text,
        _phone.text,
        _password.text,
      );
    } else {
      success = await auth.login(
        _phone.text,
        _password.text,
      );
    }

    if (!mounted) return;

    if (!success) {
      setState(() => _error = auth.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isRegister = widget.isRegister;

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
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: AppTheme.primary,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Icon(
                          Icons.local_shipping_outlined,
                          color: Colors.white,
                          size: 44,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    const Text(
                      'CargoFlow',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkPurple,
                      ),
                    ),

                    const SizedBox(height: 32),

                    Text(
                      isRegister ? 'Бүртгүүлэх' : 'Нэвтрэх',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 20),

                    if (isRegister) ...[
                      TextFormField(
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
                      controller: _password,
                      validator: Validators.password,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Нууц үг',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword =
                                  !_obscurePassword;
                            });
                          },
                        ),
                      ),
                    ),

                    if (isRegister) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirmPassword,
                        obscureText: true,
                        validator: (value) {
                          if (value != _password.text) {
                            return 'Нууц үг таарахгүй байна';
                          }
                          return null;
                        },
                        decoration: const InputDecoration(
                          labelText: 'Нууц үг давтах',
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

                    const SizedBox(height: 24),

                    FilledButton(
                      onPressed: auth.isLoading ? null : _submit,
                      child: auth.isLoading
                          ? const CircularProgressIndicator()
                          : Text(
                              isRegister
                                  ? 'Бүртгэл үүсгэх'
                                  : 'Нэвтрэх',
                            ),
                    ),

                    const SizedBox(height: 10),

                    TextButton(
                      onPressed: auth.isLoading
                          ? null
                          : () => context.go(
                                isRegister
                                    ? '/login'
                                    : '/register',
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