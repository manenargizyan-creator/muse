import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../notifications/services/notification_push_service.dart';

class UsernameAlreadyTakenException implements Exception {
  const UsernameAlreadyTakenException();

  @override
  String toString() => 'Այս օգտանունն արդեն զբաղված է։';
}

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  bool get isEmailVerified => _auth.currentUser?.emailVerified ?? false;

  // EMAIL REGISTRATION

  Future<UserCredential> registerWithEmail({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    final cleanName = name.trim();
    final cleanUsername = username.trim();
    final normalizedUsername = cleanUsername.toLowerCase();
    final cleanEmail = email.trim();

    if (cleanName.isEmpty ||
        cleanUsername.isEmpty ||
        cleanEmail.isEmpty ||
        password.isEmpty) {
      throw ArgumentError('Բոլոր դաշտերը պարտադիր են։');
    }

    if (!RegExp(r'^[a-zA-Z0-9_]{3,20}$').hasMatch(cleanUsername)) {
      throw ArgumentError(
        'Օգտանունը պետք է լինի 3-20 նիշ և պարունակի միայն անգլերեն տառեր, թվեր կամ _ նշանը։',
      );
    }

    UserCredential? userCredential;

    try {
      userCredential = await _auth.createUserWithEmailAndPassword(
        email: cleanEmail,
        password: password,
      );

      final user = userCredential.user;

      if (user == null) {
        throw Exception('Օգտատիրոջ ստեղծումը չհաջողվեց։');
      }

      final usernameRef =
          _firestore.collection('usernames').doc(normalizedUsername);

      final userRef = _firestore.collection('users').doc(user.uid);

      await _firestore.runTransaction((transaction) async {
        final usernameSnapshot = await transaction.get(usernameRef);

        if (usernameSnapshot.exists) {
          throw const UsernameAlreadyTakenException();
        }

        transaction.set(usernameRef, {
          'uid': user.uid,
          'username': cleanUsername,
        });

        transaction.set(userRef, {
          'uid': user.uid,
          'name': cleanName,
          'username': cleanUsername,
          'usernameLower': normalizedUsername,
          'email': cleanEmail,
          'photoUrl': null,
          'bio': '',
          'followersCount': 0,
          'followingCount': 0,
          'createdAt': FieldValue.serverTimestamp(),
        });
      });

      await user.updateDisplayName(cleanName);
      await user.sendEmailVerification();

      return userCredential;
    } catch (e) {
      final user = userCredential?.user;

      if (user != null) {
        try {
          await user.delete();
        } catch (_) {
          // Preserve the original registration error.
        }
      }

      rethrow;
    }
  }

  // EMAIL LOGIN

  Future<UserCredential> loginWithEmail({
    required String email,
    required String password,
  }) async {
    return _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
  }

  // EMAIL VERIFICATION

  Future<void> sendEmailVerification() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Օգտատերը մուտք գործած չէ։');
    }

    if (!user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  Future<void> reloadCurrentUser() async {
    await _auth.currentUser?.reload();
  }

  // PASSWORD RESET

  Future<void> sendPasswordResetEmail({required String email}) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // PHONE VERIFICATION

  Future<void> sendPhoneCode({
    required String phoneNumber,
    required Function(String verificationId, int? resendToken) codeSent,
    required Function(FirebaseAuthException error) verificationFailed,
    required Function(PhoneAuthCredential credential) verificationCompleted,
    required Function(String verificationId) codeAutoRetrievalTimeout,
    int? forceResendingToken,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber.trim(),
      forceResendingToken: forceResendingToken,
      verificationCompleted: verificationCompleted,
      verificationFailed: verificationFailed,
      codeSent: codeSent,
      codeAutoRetrievalTimeout: codeAutoRetrievalTimeout,
    );
  }

  // PHONE REGISTRATION

  Future<UserCredential> registerWithPhoneCredential({
    required String name,
    required String username,
    required String phoneNumber,
    required PhoneAuthCredential credential,
  }) async {
    final cleanName = name.trim();
    final cleanUsername = username.trim();
    final normalizedUsername = cleanUsername.toLowerCase();
    final cleanPhone = phoneNumber.trim();

    if (cleanName.isEmpty || cleanUsername.isEmpty || cleanPhone.isEmpty) {
      throw ArgumentError('Բոլոր դաշտերը պարտադիր են։');
    }

    if (!RegExp(r'^[a-zA-Z0-9_]{3,20}$').hasMatch(cleanUsername)) {
      throw ArgumentError('Օգտանունը պետք է լինի 3-20 նիշ։');
    }

    final userCredential = await _auth.signInWithCredential(credential);

    final user = userCredential.user;

    if (user == null) {
      throw Exception('Հեռախոսային հաշվի ստեղծումը չհաջողվեց։');
    }

    try {
      final usernameRef =
          _firestore.collection('usernames').doc(normalizedUsername);

      final userRef = _firestore.collection('users').doc(user.uid);

      await _firestore.runTransaction((transaction) async {
        final usernameSnapshot = await transaction.get(usernameRef);

        final userSnapshot = await transaction.get(userRef);

        if (usernameSnapshot.exists &&
            usernameSnapshot.data()?['uid'] != user.uid) {
          throw const UsernameAlreadyTakenException();
        }

        if (!userSnapshot.exists) {
          transaction.set(usernameRef, {
            'uid': user.uid,
            'username': cleanUsername,
          });

          transaction.set(userRef, {
            'uid': user.uid,
            'name': cleanName,
            'username': cleanUsername,
            'usernameLower': normalizedUsername,
            'email': '',
            'phoneNumber': cleanPhone,
            'photoUrl': null,
            'bio': '',
            'followersCount': 0,
            'followingCount': 0,
            'createdAt': FieldValue.serverTimestamp(),
          });
        }
      });

      await user.updateDisplayName(cleanName);

      return userCredential;
    } catch (e) {
      await _auth.signOut();
      rethrow;
    }
  }

  // PHONE LOGIN

  Future<UserCredential> loginWithPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );

    return _auth.signInWithCredential(credential);
  }

  // GENERAL AUTHENTICATION

  Future<UserCredential> signInWithCredential(AuthCredential credential) async {
    return _auth.signInWithCredential(credential);
  }

  Future<void> signOut() async {
    await NotificationPushService.instance.unregisterCurrentToken();
    await _auth.signOut();
  }
}
