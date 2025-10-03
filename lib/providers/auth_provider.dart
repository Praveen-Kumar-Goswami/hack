import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/driver_model.dart';
import '../services/firestore_service.dart';

class AuthProvider with ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirestoreService _firestoreService = FirestoreService();
  
  Driver? _driver;
  bool _isLoading = false;
  String? _errorMessage;

  Driver? get driver => _driver;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _driver != null;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _errorMessage = error;
    notifyListeners();
  }

  Future<bool> signInWithPhone(String phoneNumber, String password) async {
    try {
      _setLoading(true);
      _setError(null);

      // First, try to sign in with email/password using phone as email
      final credential = await _auth.signInWithEmailAndPassword(
        email: '$phoneNumber@mertiee.com', // Using phone as email
        password: password,
      );

      if (credential.user != null) {
        await _loadDriverData(credential.user!.uid);
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signInWithOTP(String phoneNumber, String otp) async {
    try {
      _setLoading(true);
      _setError(null);

      final credential = await PhoneAuthProvider.credential(
        verificationId: _verificationId,
        smsCode: otp,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      
      if (userCredential.user != null) {
        await _loadDriverData(userCredential.user!.uid);
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  String? _verificationId;

  Future<bool> sendOTP(String phoneNumber) async {
    try {
      _setLoading(true);
      _setError(null);

      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          // Auto-verification completed
          final userCredential = await _auth.signInWithCredential(credential);
          if (userCredential.user != null) {
            await _loadDriverData(userCredential.user!.uid);
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          _setError(_getAuthErrorMessage(e.code));
        },
        codeSent: (String verificationId, int? resendToken) {
          _verificationId = verificationId;
          _setLoading(false);
        },
        codeAutoRetrievalTimeout: (String verificationId) {
          _verificationId = verificationId;
        },
        timeout: const Duration(seconds: 60),
      );
      return true;
    } catch (e) {
      _setError('Failed to send OTP: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> registerDriver({
    required String phoneNumber,
    required String password,
    required String fullName,
    required String email,
    required String hospitalId,
    required String ambulanceNumber,
    required String aadhaarImageUrl,
  }) async {
    try {
      _setLoading(true);
      _setError(null);

      // Create user with email/password using phone as email
      final credential = await _auth.createUserWithEmailAndPassword(
        email: '$phoneNumber@mertiee.com',
        password: password,
      );

      if (credential.user != null) {
        // Create driver document
        final driver = Driver(
          uid: credential.user!.uid,
          phoneNumber: phoneNumber,
          fullName: fullName,
          email: email,
          hospitalId: hospitalId,
          ambulanceNumber: ambulanceNumber,
          aadhaarImageUrl: aadhaarImageUrl,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _firestoreService.createDriver(driver);
        _driver = driver;
        notifyListeners();
        return true;
      }
      return false;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      _setError('Registration failed: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _loadDriverData(String uid) async {
    try {
      final driver = await _firestoreService.getDriver(uid);
      if (driver != null) {
        _driver = driver;
        notifyListeners();
      }
    } catch (e) {
      _setError('Failed to load driver data: ${e.toString()}');
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
      _driver = null;
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _setError('Sign out failed: ${e.toString()}');
    }
  }

  Future<void> updateDriver(Driver updatedDriver) async {
    try {
      _setLoading(true);
      _setError(null);

      await _firestoreService.updateDriver(updatedDriver);
      _driver = updatedDriver;
      notifyListeners();
    } catch (e) {
      _setError('Update failed: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      _setLoading(true);
      _setError(null);

      final user = _auth.currentUser;
      if (user == null) return false;

      // Re-authenticate user
      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: currentPassword,
      );

      await user.reauthenticateWithCredential(credential);
      await user.updatePassword(newPassword);
      
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(_getAuthErrorMessage(e.code));
      return false;
    } catch (e) {
      _setError('Password change failed: ${e.toString()}');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  String _getAuthErrorMessage(String errorCode) {
    switch (errorCode) {
      case 'user-not-found':
        return 'No driver found with this phone number.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'A driver with this phone number already exists.';
      case 'weak-password':
        return 'Password is too weak.';
      case 'invalid-email':
        return 'Invalid phone number format.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'invalid-verification-code':
        return 'Invalid OTP code.';
      case 'invalid-verification-id':
        return 'Invalid verification ID.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}

