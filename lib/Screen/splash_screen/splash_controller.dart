import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

import '../../app_initializer.dart';
import '../../helper/connectivity/connectivity_controller.dart';
import '../../helper/custom/no_internet_widget.dart';
import '../../helper/global_utilities.dart';
import '../../helper/storge/auth_storage.dart';
import '../auth/auth_screen.dart';
import '../home/home_screen.dart';

class SplashController extends GetxController {
  final isLoading = true.obs;
  final AuthStorage _authStorage = AuthStorage();

  @override
  void onInit() {
    super.onInit();
    Get.put(ConnectivityController(), permanent: true);
    prepareAndNavigate();
  }

  Future<void> prepareAndNavigate() async {
    isLoading.value = true;

    try {
      await AppInitializer.initialize();
    } on AppInitializerException {
      isLoading.value = false;
      GlobalUtilities().scaleDialog(
        NoInternetWidget(onTap: prepareAndNavigate),
        dismissible: false,
      );
      return;
    }

    await _navigateNext();
    isLoading.value = false;
  }

  Future<void> _navigateNext() async {
    try {
      final saved = await _authStorage.loadCredentials();
      final user = FirebaseAuth.instance.currentUser;

      // If user didn't choose "remember me", we don't keep authenticated session after app restart.
      if (user != null && !saved.rememberMe) {
        await FirebaseAuth.instance.signOut();
        Get.off(() => const AuthScreen());
        return;
      }

      final nextScreen = user != null ? const HomeScreen() : const AuthScreen();
      Get.off(() => nextScreen);
    } catch (_) {
      Get.off(() => const AuthScreen());
    }
  }
}
