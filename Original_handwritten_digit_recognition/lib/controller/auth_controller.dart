import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:handwritten_digit_recognition/views/Home_screen.dart';
 // Your home screen

class AuthController extends GetxController {
  static AuthController get instance => Get.find();
  final FirebaseAuth _auth = FirebaseAuth.instance;

  var isLoading = false.obs;
  var user = Rxn<User?>();  // User can be nullable

  @override
  void onReady() {
    super.onReady();
    // Ensure correct user binding stream
    user.bindStream(_auth.authStateChanges().map((user) => user));
  }

  Future<void> register(String email, String password) async {
    try {
      isLoading.value = true;
      await _auth.createUserWithEmailAndPassword(email: email, password: password);
      isLoading.value = false;
      Get.snackbar("Success", "Account created");
      Get.offAll(() => MainApp());  // Navigate to home screen after sign up
    } catch (e) {
      isLoading.value = false;
      Get.snackbar("Error", e.toString());
    }
  }

  Future<void> login(String email, String password) async {
    try {
      isLoading.value = true;
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      isLoading.value = false;
      Get.offAll(() => MainApp());  // Navigate to home screen after login
    } catch (e) {
      isLoading.value = false;
      Get.snackbar("Login Failed", e.toString());
    }
  }

  Future<void> logout() async {
    await _auth.signOut();
    Get.snackbar("Logout", "You have been logged out.");
  }
}
