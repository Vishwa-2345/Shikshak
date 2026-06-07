import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shikshak_setu/core/theme/app_colors.dart';
import 'package:shikshak_setu/core/services/localization.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _showPass = false;
  String? _error;
  final String _lang = 'English';

  @override
  void dispose() {
    _nameCtrl.dispose();
    _codeCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IconButton(
                onPressed: () => context.go('/landing'),
                icon: const Icon(Icons.arrow_back, color: AppColors.slateDeep),
              ),
              const SizedBox(height: 12),
              Text(
                Localization.translate('signin_header', _lang),
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateDeep,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4, bottom: 24),
                child: Text(
                  Localization.translate('signin_sub', _lang),
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.slateMuted,
                  ),
                ),
              ),
              _buildField(
                Localization.translate('signin_username_lbl', _lang),
                _nameCtrl,
                hint: Localization.translate('signin_username_ph', _lang),
                icon: Icons.person,
              ),
              const SizedBox(height: 16),
              _buildField(
                Localization.translate('signin_school_code_lbl', _lang),
                _codeCtrl,
                hint: Localization.translate('signin_school_code_ph', _lang),
                icon: Icons.school,
              ),
              const SizedBox(height: 16),
              _buildField(
                Localization.translate('signin_password_lbl', _lang),
                _passCtrl,
                icon: Icons.lock,
                obscure: true,
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    _error!,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: AppColors.coral,
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              Text(
                Localization.translate('signin_quick_demo', _lang),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.slateMuted,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _DemoProfileCard(
                    name: 'Meena Deshpande',
                    school: 'ZP Primary Nagpur',
                    isActive: _nameCtrl.text == 'Meena Deshpande',
                    onTap: () => setState(() {
                      _nameCtrl.text = 'Meena Deshpande';
                      _codeCtrl.text = '27240815102';
                      _passCtrl.text = 'password123';
                      _error = null;
                    }),
                  ),
                  const SizedBox(width: 12),
                  _DemoProfileCard(
                    name: 'Suresh Kamble',
                    school: 'GPS Wardha',
                    isActive: _nameCtrl.text == 'Suresh Kamble',
                    onTap: () => setState(() {
                      _nameCtrl.text = 'Suresh Kamble';
                      _codeCtrl.text = '27240911004';
                      _passCtrl.text = 'password123';
                      _error = null;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: () {
                    if (_nameCtrl.text.isEmpty ||
                        _codeCtrl.text.isEmpty ||
                        _passCtrl.text.isEmpty) {
                      setState(
                        () => _error = Localization.translate(
                          'signin_err_fields',
                          _lang,
                        ),
                      );
                    } else {
                      context.go('/home');
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.amber,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    Localization.translate('signin_submit', _lang),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        Localization.translate('signin_new_here', _lang),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.slateMuted,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => context.go('/onboarding/language'),
                        child: Text(
                          Localization.translate('signin_register_link', _lang),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.amber,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildField(
    String label,
    TextEditingController ctrl, {
    String? hint,
    IconData? icon,
    bool obscure = false,
  }) {
    return TextFormField(
      controller: ctrl,
      obscureText: obscure && !_showPass,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: AppColors.white,
        prefixIcon: icon != null ? Icon(icon, color: AppColors.amber) : null,
        suffixIcon: obscure
            ? IconButton(
                icon: Icon(
                  _showPass ? Icons.visibility : Icons.visibility_off,
                  color: AppColors.slateMuted,
                ),
                onPressed: () => setState(() => _showPass = !_showPass),
              )
            : null,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.creamDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.creamDark),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.amber, width: 2),
        ),
      ),
    );
  }
}

class _DemoProfileCard extends StatelessWidget {
  final String name;
  final String school;
  final bool isActive;
  final VoidCallback onTap;
  const _DemoProfileCard({
    required this.name,
    required this.school,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isActive ? AppColors.amberTint : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isActive ? AppColors.amber : AppColors.creamDark,
              width: isActive ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: isActive ? AppColors.amber : AppColors.amberTint,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.person,
                      size: 14,
                      color: isActive ? Colors.white : AppColors.amber,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppColors.slateDeep,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                school,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.slateMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
