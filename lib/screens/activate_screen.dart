import 'package:flutter/material.dart';

import '../theme.dart';
import '../demo_accounts.dart';

class ActivateScreen extends StatefulWidget {
  const ActivateScreen({super.key});

  @override
  State<ActivateScreen> createState() => _ActivateScreenState();
}

class _ActivateScreenState extends State<ActivateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _regNo = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  DateTime? _dob;
  bool _hidePassword = true;
  bool _hideConfirm = true;

  bool get _passwordStrong {
    final p = _password.text;

    return p.length >= 8 &&
        RegExp(r'[A-Z]').hasMatch(p) &&
        RegExp(r'[a-z]').hasMatch(p) &&
        RegExp(r'[0-9]').hasMatch(p) &&
        RegExp(r'[!@#$%^&*(),.?":{}|<>_\-+=\[\]\\\/;~`]').hasMatch(p);
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25),
      firstDate: DateTime(1920),
      lastDate: now,
      builder: (context, child) {
        return Theme(data: buildTheme(), child: child!);
      },
    );

    if (picked != null) {
      setState(() => _dob = picked);
    }
  }

  void _validateDetails() {
    if (!_formKey.currentState!.validate()) return;

    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your date of birth.')),
      );
      return;
    }

    final registration = _regNo.text.trim().toUpperCase();

    final activated = DemoAccounts.activate(registration, _password.text);

    if (!activated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Activation failed. This account may already be activated.',
          ),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Account activated successfully! Please log in.'),
      ),
    );

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  void dispose() {
    _regNo.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.border),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your details',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: AppColors.text,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 24),

                      // Registration number
                      TextFormField(
                        controller: _regNo,
                        textCapitalization: TextCapitalization.characters,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Registration number',
                          hintText: 'e.g. RS-1066',
                          prefixIcon: Icon(Icons.badge_outlined),
                        ),
                        validator: (value) {
                          final reg = value?.trim().toUpperCase() ?? '';

                          if (reg.isEmpty) {
                            return 'Enter your registration number';
                          }

                          if (!DemoAccounts.isValidRegistration(reg)) {
                            return 'Use RS- followed by 4 digits';
                          }

                          if (DemoAccounts.accounts.containsKey(reg)) {
                            return 'This account is already activated';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      // Date of birth
                      OutlinedButton(
                        onPressed: _pickDob,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(56),
                          foregroundColor: AppColors.text,
                          side: const BorderSide(color: AppColors.border),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month_outlined),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                _dob == null
                                    ? 'Date of birth'
                                    : '${_dob!.day.toString().padLeft(2, '0')}/'
                                          '${_dob!.month.toString().padLeft(2, '0')}/'
                                          '${_dob!.year}',
                              ),
                            ),
                            const Icon(Icons.keyboard_arrow_down),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Password heading
                      Text(
                        'Create a password',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.text,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Use at least 8 characters, including uppercase, '
                        'lowercase, a number and a special character.',
                        style: TextStyle(color: AppColors.muted),
                      ),
                      const SizedBox(height: 18),

                      // New password
                      TextFormField(
                        controller: _password,
                        obscureText: _hidePassword,
                        onChanged: (_) {
                          setState(() {});
                        },
                        decoration: InputDecoration(
                          labelText: 'New password',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _hidePassword = !_hidePassword;
                              });
                            },
                            icon: Icon(
                              _hidePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Create a password';
                          }

                          if (!_passwordStrong) {
                            return 'Use a strong password as described above';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 18),

                      // Confirm password
                      TextFormField(
                        controller: _confirm,
                        obscureText: _hideConfirm,
                        decoration: InputDecoration(
                          labelText: 'Confirm password',
                          prefixIcon: const Icon(Icons.lock_reset),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _hideConfirm = !_hideConfirm;
                              });
                            },
                            icon: Icon(
                              _hideConfirm
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Confirm your password';
                          }

                          if (value != _password.text) {
                            return 'Passwords do not match';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 28),

                      // Activate account
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _validateDetails,
                          child: const Text('Activate account  →'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
