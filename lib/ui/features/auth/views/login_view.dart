import 'package:flutter/material.dart';

import '../../../../data/repositories/auth_repository.dart';
import '../../profile/view_models/profile_view_model.dart';

/// Flipkart-inspired login screen with Phone/Email + OTP verification and Skip.
class LoginView extends StatefulWidget {
  const LoginView({
    super.key,
    required this.profileViewModel,
  });

  final ProfileViewModel profileViewModel;

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _identifierController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  bool _useEmail = false;
  bool _otpStep = false;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _identifierController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  void _sendOtp() {
    final input = _identifierController.text.trim();
    if (input.isEmpty) {
      setState(() {
        _errorText = _useEmail
            ? 'Please enter your email address'
            : 'Please enter your 10-digit phone number';
      });
      return;
    }
    if (_useEmail && !AuthRepository.isValidEmail(input)) {
      setState(() => _errorText = 'Please enter a valid email address');
      return;
    }
    if (!_useEmail && !RegExp(r'^\d{10}$').hasMatch(input.replaceAll(RegExp(r'\D'), ''))) {
      setState(() => _errorText = 'Please enter a valid 10-digit mobile number');
      return;
    }
    setState(() {
      _errorText = null;
      _otpStep = true;
    });
  }

  void _verifyAndLogin() {
    final otp = _otpController.text.trim();
    if (otp != AuthRepository.demoOtp) {
      setState(
        () => _errorText = 'Invalid OTP. Enter demo OTP ${AuthRepository.demoOtp}',
      );
      return;
    }
    final identifier = _identifierController.text.trim();
    widget.profileViewModel.login(
      name: _nameController.text.trim(),
      phone: _useEmail ? null : identifier,
      email: _useEmail ? identifier : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.colorScheme.primary,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: <Widget>[
            // Flipkart-style blue top bar with brand & Skip
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      const Icon(
                        Icons.shopping_bag_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'ShopSwift',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFC107),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'PLUS',
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      const Spacer(),
                      TextButton(
                        key: const Key('skip_login_btn'),
                        onPressed: widget.profileViewModel.skipLogin,
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white,
                        ),
                        child: const Text(
                          'Skip',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Log in for the best experience',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Access orders, saved addresses, SuperCoins & exclusive deals',
                    style: TextStyle(
                      color: Colors.white.withAlpha(220),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            // Theme-aware rounded sheet body
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(24)),
                ),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
                  children: <Widget>[
                    if (!_otpStep) ...<Widget>[
                      Text(
                        _useEmail
                            ? 'Enter your Email ID to continue'
                            : 'Enter your Mobile Number to continue',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _nameController,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                          labelText: 'Full Name (optional)',
                          prefixIcon: Icon(Icons.person_outline_rounded),
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        key: const Key('login_identifier_field'),
                        controller: _identifierController,
                        keyboardType: _useEmail
                            ? TextInputType.emailAddress
                            : TextInputType.phone,
                        decoration: InputDecoration(
                          labelText:
                              _useEmail ? 'Email Address' : 'Phone Number',
                          prefixText: _useEmail ? null : '+91 ',
                          prefixIcon: Icon(
                            _useEmail
                                ? Icons.email_outlined
                                : Icons.phone_android_rounded,
                          ),
                          errorText: _errorText,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            setState(() {
                              _useEmail = !_useEmail;
                              _identifierController.clear();
                              _errorText = null;
                            });
                          },
                          child: Text(
                            _useEmail
                                ? 'Use Phone Number instead'
                                : 'Use Email ID instead',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () {
                          showDialog<void>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Terms & Privacy Policy'),
                              content: const Text(
                                'ShopSwift is a demo marketplace app by Sahil Yadav. '
                                'All product listings, promo codes, OTP login, and '
                                'checkout flows run locally in-memory with no external '
                                'data collection or real payments.',
                              ),
                              actions: <Widget>[
                                FilledButton(
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          );
                        },
                        child: Text(
                          'By continuing, you agree to ShopSwift\'s Terms of Use and Privacy Policy.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('login_continue_btn'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFFB641B),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _sendOtp,
                          child: const Text(
                            'Continue',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ] else ...<Widget>[
                      Text(
                        'Verify OTP',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Sent a 4-digit verification code to ${_identifierController.text.trim()} (Demo OTP: 1234)',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        key: const Key('otp_field'),
                        controller: _otpController,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        decoration: InputDecoration(
                          labelText: 'Enter OTP',
                          hintText: '1234',
                          prefixIcon: const Icon(Icons.lock_outline_rounded),
                          errorText: _errorText,
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('verify_otp_btn'),
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFFB641B),
                            foregroundColor: Colors.white,
                          ),
                          onPressed: _verifyAndLogin,
                          child: const Text(
                            'Verify & Login',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _otpStep = false;
                            _otpController.clear();
                            _errorText = null;
                          });
                        },
                        child: Text(
                          _useEmail
                              ? 'Change Email Address'
                              : 'Change Phone Number',
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
