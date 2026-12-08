import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _usernameController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;

    _nameController.text = user?.displayName ?? '';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      setState(() {
        _errorMessage = 'Նախ պետք է մուտք գործես քո հաշիվ։';
      });
      return;
    }

    final name = _nameController.text.trim();
    final username = _usernameController.text.trim();
    final normalizedUsername = username.toLowerCase();

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final userRef = _firestore.collection('users').doc(user.uid);

      final usernameRef = _firestore
          .collection('usernames')
          .doc(normalizedUsername);

      await _firestore.runTransaction((transaction) async {
        final userSnapshot = await transaction.get(userRef);
        final usernameSnapshot = await transaction.get(usernameRef);

        if (userSnapshot.exists) {
          return;
        }

        if (usernameSnapshot.exists) {
          final existingUid = usernameSnapshot.data()?['uid'];

          if (existingUid != user.uid) {
            throw Exception('USERNAME_TAKEN');
          }
        } else {
          transaction.set(usernameRef, {'uid': user.uid, 'username': username});
        }

        transaction.set(userRef, {
          'uid': user.uid,
          'name': name,
          'username': username,
          'usernameLower': normalizedUsername,
          'email': user.email ?? '',
          'photoUrl': null,
          'bio': '',
          'followersCount': 0,
          'followingCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
        });
      });

      if (!mounted) return;

      context.go('/');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        if (e.toString().contains('USERNAME_TAKEN')) {
          _errorMessage = 'Այս username-ն արդեն զբաղված է։';
        } else if (e is FirebaseException) {
          _errorMessage = 'Տվյալները պահպանել չհաջողվեց։ Սխալ՝ ${e.code}';
        } else {
          _errorMessage = 'Սխալ տեղի ունեցավ։ Փորձիր կրկին։';
        }
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F5F8),
      appBar: AppBar(
        title: const Text(
          'Complete your profile',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFFF9F5F8),
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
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
                    const Icon(
                      Icons.auto_awesome,
                      size: 64,
                      color: Color(0xFFB45B91),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'Welcome to Muse!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF302431),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Լրացրու տվյալներդ՝ քո ստեղծագործական պրոֆիլը ստեղծելու համար։',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 32),

                    TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                        labelText: 'Անուն',
                        prefixIcon: const Icon(Icons.person_outline),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Մուտքագրիր անունդ։';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 18),

                    TextFormField(
                      controller: _usernameController,
                      decoration: InputDecoration(
                        labelText: 'Username',
                        prefixText: '@',
                        prefixIcon: const Icon(Icons.alternate_email),
                        helperText: '3–20 նիշ՝ տառեր, թվեր կամ _',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      validator: (value) {
                        final username = value?.trim() ?? '';

                        if (username.isEmpty) {
                          return 'Մուտքագրիր username։';
                        }

                        if (!RegExp(
                          r'^[a-zA-Z0-9_]{3,20}$',
                        ).hasMatch(username)) {
                          return 'Օգտագործիր 3–20 տառ, թիվ կամ _։';
                        }

                        return null;
                      },
                    ),

                    if (_errorMessage != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.red, fontSize: 14),
                      ),
                    ],

                    const SizedBox(height: 28),

                    ElevatedButton(
                      onPressed: _isLoading ? null : _saveProfile,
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
                          : const Text(
                              'Create profile',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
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
