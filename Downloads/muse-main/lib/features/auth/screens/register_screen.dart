import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/auth_provider.dart';
import '../services/auth_service.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _smsCodeController = TextEditingController();

  bool _isEmailMode = true;
  bool _isLoading = false;
  bool _smsSent = false;
  bool _registrationCompleted = false;

  String? _verificationId;
  int? _resendToken;

  AuthService get _authService => ref.read(authServiceProvider);

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _smsCodeController.dispose();
    super.dispose();
  }

  // EMAIL REGISTRATION

  Future<void> _registerWithEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.registerWithEmail(
        name: _nameController.text,
        username: _usernameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (!mounted) return;

      _showMessage(
        'Գրանցումը հաջողվեց։ Ստուգիր էլեկտրոնային փոստդ՝ հասցեն հաստատելու համար։',
      );
    } on UsernameAlreadyTakenException {
      _showMessage('Այս օգտանունն արդեն զբաղված է։');
    } on FirebaseAuthException catch (e) {
      _showAuthError(e);
    } catch (e) {
      _showMessage('Գրանցման սխալ՝ $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // SEND PHONE VERIFICATION CODE

  Future<void> _sendPhoneCode() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      await _authService.sendPhoneCode(
        phoneNumber: _phoneController.text.trim(),
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _completePhoneRegistration(credential);
        },
        verificationFailed: (FirebaseAuthException error) {
          debugPrint('FIREBASE ERROR CODE: ${error.code}');
          debugPrint('FIREBASE ERROR MESSAGE: ${error.message}');

          if (!mounted) return;

          setState(() => _isLoading = false);

          _showAuthError(error);
        },
        codeSent: (String verificationId, int? resendToken) {
          if (!mounted) return;

          setState(() {
            _verificationId = verificationId;
            _resendToken = resendToken;
            _smsSent = true;
            _isLoading = false;
          });

          _showMessage('Հաստատման կոդը պատրաստ է։ Մուտքագրիր այն։');
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
        forceResendingToken: _resendToken,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('FIREBASE ERROR CODE: ${e.code}');
      debugPrint('FIREBASE ERROR MESSAGE: ${e.message}');
      _showAuthError(e);
    } catch (e) {
      debugPrint('PHONE VERIFICATION ERROR: $e');
      _showMessage('Հեռախոսի հաստատման սխալ՝ $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // COMPLETE PHONE REGISTRATION

  Future<void> _completePhoneRegistration(
    PhoneAuthCredential credential,
  ) async {
    if (_registrationCompleted || !mounted) return;

    setState(() => _isLoading = true);

    try {
      await _authService.registerWithPhoneCredential(
        name: _nameController.text,
        username: _usernameController.text,
        phoneNumber: _phoneController.text,
        credential: credential,
      );

      _registrationCompleted = true;

      if (!mounted) return;

      _showMessage('Հեռախոսահամարդ հաստատվեց։ Գրանցումը հաջողվեց։');
    } on UsernameAlreadyTakenException {
      _showMessage('Այս օգտանունն արդեն զբաղված է։');
    } on FirebaseAuthException catch (e) {
      debugPrint('REGISTRATION ERROR CODE: ${e.code}');
      debugPrint('REGISTRATION ERROR MESSAGE: ${e.message}');
      _showAuthError(e);
    } catch (e) {
      _showMessage('Գրանցման սխալ՝ $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // VERIFY SMS CODE

  Future<void> _verifySmsCode() async {
    if (_verificationId == null) {
      _showMessage('Նախ անհրաժեշտ է ստանալ հաստատման կոդը։');
      return;
    }

    if (_smsCodeController.text.trim().isEmpty) {
      _showMessage('Մուտքագրիր հաստատման կոդը։');
      return;
    }

    setState(() => _isLoading = true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: _smsCodeController.text.trim(),
      );

      await _completePhoneRegistration(credential);
    } catch (e) {
      _showMessage('Կոդի հաստատման սխալ՝ $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // FIREBASE ERROR HANDLING

  void _showAuthError(FirebaseAuthException error) {
    debugPrint('FIREBASE ERROR CODE: ${error.code}');
    debugPrint('FIREBASE ERROR MESSAGE: ${error.message}');

    final message = switch (error.code) {
      'email-already-in-use' => 'Այս էլեկտրոնային փոստն արդեն գրանցված է։',
      'invalid-email' => 'Էլեկտրոնային փոստի հասցեն սխալ է։',
      'weak-password' => 'Գաղտնաբառը չափազանց թույլ է։',
      'user-not-found' => 'Օգտատեր չի գտնվել։',
      'wrong-password' || 'invalid-credential' => 'Մուտքի տվյալները սխալ են։',
      'invalid-phone-number' => 'Հեռախոսահամարի ձևաչափը սխալ է։',
      'invalid-verification-code' => 'Հաստատման կոդը սխալ է։',
      'session-expired' =>
        'Հաստատման կոդի ժամկետն ավարտվել է։ Նոր կոդ պահանջիր։',
      'too-many-requests' =>
        'Չափազանց շատ փորձեր են կատարվել։ Փորձիր ավելի ուշ։',
      'operation-not-allowed' =>
        'Firebase-ում հեռախոսով մուտքի գործողությունը թույլատրված չէ։',
      'app-not-authorized' => 'Android հավելվածը Firebase-ում լիազորված չէ։',
      'captcha-check-failed' => 'Հավելվածի անվտանգության ստուգումը չհաջողվեց։',
      'quota-exceeded' => 'SMS ուղարկելու սահմանաչափը սպառվել է։',
      'network-request-failed' => 'Ինտերնետ կապի խնդիր կա։',
      _ => error.message ?? 'Անհայտ Firebase սխալ։',
    };

    _showMessage('$message\nՍխալի կոդ՝ ${error.code}');
  }

  // SHOW MESSAGE

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 5)),
    );
  }

  // INPUT DECORATION

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFF9C6ADE), width: 2),
      ),
    );
  }

  // MAIN UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ստեղծել հաշիվ'), centerTitle: true),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(
                    Icons.palette_outlined,
                    size: 65,
                    color: Color(0xFF9C6ADE),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Բարի գալուստ Muse',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Ստեղծիր քո հաշիվը և միացիր ստեղծագործական համայնքին։',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
                  ),
                  const SizedBox(height: 28),
                  SegmentedButton<bool>(
                    segments: const [
                      ButtonSegment<bool>(
                        value: true,
                        label: Text('Email'),
                        icon: Icon(Icons.email_outlined),
                      ),
                      ButtonSegment<bool>(
                        value: false,
                        label: Text('Հեռախոս'),
                        icon: Icon(Icons.phone_outlined),
                      ),
                    ],
                    selected: {_isEmailMode},
                    onSelectionChanged: _isLoading
                        ? null
                        : (selection) {
                            setState(() {
                              _isEmailMode = selection.first;
                              _smsSent = false;
                              _verificationId = null;
                              _resendToken = null;
                              _registrationCompleted = false;
                              _smsCodeController.clear();
                            });
                          },
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    decoration: _inputDecoration(
                      label: 'Անուն',
                      icon: Icons.person_outline,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Մուտքագրիր անունդ։';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _usernameController,
                    decoration: _inputDecoration(
                      label: 'Օգտանուն',
                      icon: Icons.alternate_email,
                    ),
                    validator: (value) {
                      final username = value?.trim() ?? '';

                      if (username.isEmpty) {
                        return 'Մուտքագրիր օգտանուն։';
                      }

                      if (!RegExp(r'^[a-zA-Z0-9_]{3,20}$').hasMatch(username)) {
                        return 'Օգտանունը պետք է լինի 3-20 նիշ։';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  if (_isEmailMode) ...[
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: _inputDecoration(
                        label: 'Էլեկտրոնային փոստ',
                        icon: Icons.email_outlined,
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';

                        if (email.isEmpty) {
                          return 'Մուտքագրիր էլեկտրոնային փոստը։';
                        }

                        if (!RegExp(
                          r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                        ).hasMatch(email)) {
                          return 'Մուտքագրիր վավեր էլեկտրոնային փոստ։';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _passwordController,
                      obscureText: true,
                      decoration: _inputDecoration(
                        label: 'Գաղտնաբառ',
                        icon: Icons.lock_outline,
                      ),
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return 'Գաղտնաբառը պետք է լինի առնվազն 6 նիշ։';
                        }
                        return null;
                      },
                    ),
                  ] else ...[
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration(
                        label: 'Հեռախոսահամար (+374...)',
                        icon: Icons.phone_outlined,
                      ),
                      validator: (value) {
                        final phone = value?.trim() ?? '';

                        if (!RegExp(r'^\+[1-9]\d{7,14}$').hasMatch(phone)) {
                          return 'Մուտքագրիր միջազգային ձևաչափով համարը։';
                        }
                        return null;
                      },
                    ),
                    if (_smsSent) ...[
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _smsCodeController,
                        keyboardType: TextInputType.number,
                        decoration: _inputDecoration(
                          label: 'SMS հաստատման կոդ',
                          icon: Icons.sms_outlined,
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: _isLoading
                        ? null
                        : _isEmailMode
                            ? _registerWithEmail
                            : _smsSent
                                ? _verifySmsCode
                                : _sendPhoneCode,
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF9C6ADE),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 54),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEmailMode
                                ? 'Գրանցվել'
                                : _smsSent
                                    ? 'Հաստատել կոդը'
                                    : 'Ուղարկել SMS կոդը',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                  if (!_isEmailMode && _smsSent) ...[
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: _isLoading ? null : _sendPhoneCode,
                      child: const Text('Ուղարկել նոր SMS կոդ'),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Text(
                    _isEmailMode
                        ? 'Գրանցվելուց հետո անհրաժեշտ կլինի հաստատել էլեկտրոնային փոստի հասցեն։'
                        : 'Հեռախոսահամարի հաստատման համար կօգտագործվի Firebase-ի SMS հաստատումը։',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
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
