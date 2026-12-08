import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthService _authService = AuthService();

  final TextEditingController _emailController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final TextEditingController _phoneController = TextEditingController();

  final TextEditingController _smsCodeController = TextEditingController();

  bool _usePhone = false;
  bool _codeSent = false;
  bool _isLoading = false;
  bool _obscurePassword = true;

  String? _verificationId;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _smsCodeController.dispose();
    super.dispose();
  }

  // Email login
  Future<void> _loginWithEmail() async {
    if (_emailController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      _showMessage('Լրացրու բոլոր դաշտերը։');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.loginWithEmail(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? 'Մուտքը չհաջողվեց։');
    } catch (e) {
      _showError('Տեղի ունեցավ սխալ։');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Send phone verification code
  Future<void> _sendPhoneCode() async {
    final phone = _phoneController.text.trim();

    if (phone.isEmpty) {
      _showMessage('Մուտքագրիր հեռախոսահամարը։');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.sendPhoneCode(
        phoneNumber: phone,
        codeSent: (verificationId, resendToken) {
          if (!mounted) return;

          setState(() {
            _verificationId = verificationId;
            _codeSent = true;
            _isLoading = false;
          });

          _showMessage('Հաստատման կոդն ուղարկված է։');
        },
        verificationFailed: (error) {
          _showError(error.message ?? 'Կոդն ուղարկել չհաջողվեց։');
        },
        verificationCompleted: (credential) async {
          await _loginWithCredential(credential);
        },
        codeAutoRetrievalTimeout: (verificationId) {
          _verificationId = verificationId;
        },
      );
    } catch (e) {
      _showError('Հեռախոսահամարի հաստատումը չհաջողվեց։');
    } finally {
      if (mounted && !_codeSent) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Verify SMS code
  Future<void> _verifyPhoneCode() async {
    if (_verificationId == null || _smsCodeController.text.trim().isEmpty) {
      _showMessage('Մուտքագրիր SMS կոդը։');
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await _authService.loginWithPhoneCode(
        verificationId: _verificationId!,
        smsCode: _smsCodeController.text.trim(),
      );
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? 'Սխալ հաստատման կոդ։');
    } catch (e) {
      _showError('Մուտքը չհաջողվեց։');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Automatic phone verification
  Future<void> _loginWithCredential(PhoneAuthCredential credential) async {
    try {
      setState(() => _isLoading = true);

      await _authService.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      _showError(e.message ?? 'Մուտքը չհաջողվեց։');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  void _showError(String message) {
    if (!mounted) return;

    setState(() => _errorMessage = message);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F5F8),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 58,
                    color: Color(0xFFB45B91),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Բարի վերադարձ Muse',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF302431),
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
                    'Մուտք գործիր քո հաշիվ',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 15, color: Colors.grey),
                  ),

                  const SizedBox(height: 32),

                  // Login method selector
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment(
                        value: false,
                        label: Text('Email'),
                        icon: Icon(Icons.email_outlined),
                      ),
                      ButtonSegment(
                        value: true,
                        label: Text('Հեռախոս'),
                        icon: Icon(Icons.phone_outlined),
                      ),
                    ],
                    selected: {_usePhone},
                    onSelectionChanged: (selection) {
                      setState(() {
                        _usePhone = selection.first;
                        _codeSent = false;
                        _verificationId = null;
                        _errorMessage = null;
                      });
                    },
                  ),

                  const SizedBox(height: 24),

                  if (!_usePhone) ...[
                    TextField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Էլեկտրոնային փոստ',
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      decoration: InputDecoration(
                        labelText: 'Գաղտնաբառ',
                        prefixIcon: const Icon(Icons.lock_outline),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ] else ...[
                    TextField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Հեռախոսահամար (+374...)',
                        prefixIcon: const Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    if (_codeSent) ...[
                      const SizedBox(height: 16),
                      TextField(
                        controller: _smsCodeController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'SMS հաստատման կոդ',
                          prefixIcon: const Icon(Icons.verified_outlined),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      ),
                    ],
                  ],

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _errorMessage!,
                      style: const TextStyle(color: Colors.red, fontSize: 14),
                      textAlign: TextAlign.center,
                    ),
                  ],

                  const SizedBox(height: 24),

                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : !_usePhone
                            ? _loginWithEmail
                            : _codeSent
                                ? _verifyPhoneCode
                                : _sendPhoneCode,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFB45B91),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : Text(
                            !_usePhone
                                ? 'Մուտք գործել'
                                : _codeSent
                                    ? 'Հաստատել կոդը'
                                    : 'Ուղարկել կոդը',
                          ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('Դեռ հաշիվ չունե՞ս։'),
                      TextButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterScreen(),
                            ),
                          );
                        },
                        child: const Text(
                          'Գրանցվել',
                          style: TextStyle(
                            color: Color(0xFFB45B91),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
