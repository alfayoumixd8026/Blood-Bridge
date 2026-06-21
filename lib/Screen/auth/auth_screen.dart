import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../constant/image_app.dart';
import '../../helper/lang/dictionary_map.dart';
import '../../helper/lang/locale_controller.dart';
import 'auth_controller.dart';
import 'login_screen.dart';
import 'signup_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _logoController;
  late final Animation<Offset> _logoSlide;
  late final Animation<double> _logoFade;
  late final ScrollController _scrollController;
  bool? _wasLogin;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    Get.put(AuthController());

    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    );
    _logoSlide = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeOutCubic),
    );
    _logoFade = CurvedAnimation(
      parent: _logoController,
      curve: const Interval(0.2, 1, curve: Curves.easeOut),
    );
    _logoController.forward();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _logoController.dispose();
    super.dispose();
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final localeController = Get.find<LocaleController>();

    return Obx(() {
      final _ = localeController.locale.value;

      return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          } ,

            child: GetBuilder<AuthController>(
          builder: (controller) {
            if (_wasLogin != null && _wasLogin != controller.isLogin) {
              WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToTop());
            }
            _wasLogin = controller.isLogin;

            return Scaffold(
              backgroundColor: Colors.white,
              body: SafeArea(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  child: Column(
                    children: [
                      _languageSwitcher(localeController),
                      const SizedBox(height: 18),
                      _logoHeader(),
                      const SizedBox(height: 18),
                      _authCard(controller: controller),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    });
  }

  Widget _authCard({
    required AuthController controller,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE7E2E3)),
      ),
      child: Column(
        children: [
          _tabSelector(controller),
          const SizedBox(height: 18),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOutCubic,
            alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 900),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              layoutBuilder: (currentChild, previousChildren) {
                return Stack(
                  alignment: Alignment.topCenter,
                  clipBehavior: Clip.hardEdge,
                  children: [
                    ...previousChildren,
                    ?currentChild,
                  ],
                );
              },
              transitionBuilder: (child, animation) {
                final direction = controller.tabDirection.toDouble();
                final slide = Tween<Offset>(
                  begin: Offset(0.18 * direction, 0),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                );
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: slide, child: child),
                );
              },
              child: controller.isLogin
                  ? const LoginScreen(key: ValueKey('login'))
                  : const SignUpScreen(key: ValueKey('signup')),
            ),
          ),
        ],
      ),
    );
  }

  Widget _languageSwitcher(LocaleController localeController) {
    final isEnglish = localeController.locale.value.languageCode == 'en';

    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        height: 40,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFD9D4D5)),
          color: Colors.white,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _languageButton(
              title: 'EN',
              active: isEnglish,
              onTap: () => localeController.setLocale('en'),
            ),
            _languageButton(
              title: 'AR',
              active: !isEnglish,
              onTap: () => localeController.setLocale('ar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _languageButton({
    required String title,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? const Color(0xFFE7E7E6) : Colors.transparent,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: Colors.black87,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _logoHeader() {
    return SlideTransition(
      position: _logoSlide,
      child: FadeTransition(
        opacity: _logoFade,
        child: Column(
          children: [
            Image.asset(
              ImageApp().appIcon,
              width: 120,
              height: 120,
              fit: BoxFit.contain,
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabSelector(AuthController controller) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFD9D4D5)),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeInOutCubic,
            alignment: controller.isLogin
                ? AlignmentDirectional.centerStart
                : AlignmentDirectional.centerEnd,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE7E7E6),
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _tabButton(
                  title: 'Login'.lang,
                  active: controller.isLogin,
                  onTap: controller.setLoginTab,
                ),
              ),
              Expanded(
                child: _tabButton(
                  title: 'Sign Up'.lang,
                  active: !controller.isLogin,
                  onTap: controller.setSignUpTab,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tabButton({
    required String title,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        color: Colors.transparent,
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
          style: TextStyle(
            color: Colors.black87,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
          ),
          child: Text(title),
        ),
      ),
    );
  }
}
