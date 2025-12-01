import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Ambil Device ID unik
  Future<String?> _getDeviceId() async {
    DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

    if (Platform.isAndroid) {
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.id;
    } else if (Platform.isIOS) {
      IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
      return iosInfo.identifierForVendor;
    }
    return null;
  }

  // Cek user login
  bool isLoggedIn() {
    return _auth.currentUser != null;
  }

  // Sign in dengan pengecekan 1 device
  Future<String?> signIn(String email, String password) async {
    try {
      // Login Firebase
      UserCredential userCredential =
          await _auth.signInWithEmailAndPassword(email: email, password: password);

      User? user = userCredential.user;
      if (user == null) return "Login gagal";

      // Ambil device ID
      String? deviceId = await _getDeviceId();
      if (deviceId == null) return "Gagal mendapatkan device ID";

      // Ambil data user dari Firestore
      DocumentReference userRef = _firestore.collection('users').doc(user.uid);
      DocumentSnapshot userDoc = await userRef.get();

      String? storedDeviceId = userDoc.data() != null
          ? (userDoc.data() as Map<String, dynamic>)['currentDeviceId']
          : null;

      // Kalau device ID beda → blokir login
      if (storedDeviceId != null && storedDeviceId != deviceId) {
        await _auth.signOut();
        return "Akun ini sedang login di device lain";
      }

      // Update/Set device ID
      await userRef.set({'currentDeviceId': deviceId}, SetOptions(merge: true));

      return null; // null = sukses
    } catch (e) {
      print("Login error: $e");
      return "Terjadi kesalahan saat login";
    }
  }

  // Register user + simpan device ID
  Future<String?> register(String email, String password) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(email: email, password: password);

      User? user = userCredential.user;
      if (user == null) return "Register gagal";

      // Ambil device ID
      String? deviceId = await _getDeviceId();

      // Simpan user ke Firestore (termasuk device ID)
      await _firestore.collection('users').doc(user.uid).set({
        'email': email,
        'currentDeviceId': deviceId,
      });

      return null;
    } catch (e) {
      print("Register error: $e");
      return "Terjadi kesalahan saat registrasi";
    }
  }

  // Logout + hapus device ID di Firestore
  Future<void> signOut() async {
    try {
      String? uid = _auth.currentUser?.uid;

      if (uid != null) {
        final docRef = _firestore.collection('users').doc(uid);
        final docSnap = await docRef.get();

        if (docSnap.exists) {
          // Hapus currentDeviceId
          await docRef.set({'currentDeviceId': FieldValue.delete()}, SetOptions(merge: true));
        }
      }

      await _auth.signOut();
    } catch (e) {
      print("SignOut error: $e");
    }
  }
}
