import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get_utils/src/extensions/internacionalization.dart';
import 'package:get/instance_manager.dart';
import 'package:get/route_manager.dart';
import 'package:get/state_manager.dart';
import 'package:megaplug/config/app_loader.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';
import 'package:megaplug/config/theme/color_extension.dart';
import 'package:oktoast/oktoast.dart';

import 'config/clients/storage/storage_client.dart';
import 'config/constants.dart';
import 'config/environment.dart';
import 'config/language/language_model.dart';
import 'config/language/translation.dart';
import 'config/theme/app_colors.dart';
import 'presentation/splash/splash_screen.dart';
import 'presentation/examples/neocharge_presentation_layer.dart';
import 'presentation/examples/neocharge_stations_screen.dart';
import 'presentation/interface_controllers/interface_binding.dart';
import 'widgets/app_widgets/app_focus_remover.dart';

/// Theme types enum
enum AppTheme {
  original,
  neocharge,
}

/// Theme controller for managing app themes
class AppThemeController extends GetxController {
  final Rx<AppTheme> _currentTheme = AppTheme.original.obs;
  final RxBool _hasSelectedTheme = false.obs;
  
  AppTheme get currentTheme => _currentTheme.value;
  bool get hasSelectedTheme => _hasSelectedTheme.value;
  
  void setTheme(AppTheme theme) {
    _currentTheme.value = theme;
    _hasSelectedTheme.value = true;
    print('Theme set to: $theme');
  }
  
  void resetThemeSelection() {
    _hasSelectedTheme.value = false;
  }
}

class MegaPlugApp extends StatelessWidget {
  const MegaPlugApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Initialize AppThemeController
    final appThemeController = Get.put(AppThemeController());
    
    return GetMaterialApp(
      title: 'MegaPlug',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primaryColor: Colors.blue,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
        ),
        useMaterial3: true,
        extensions: <ThemeExtension<dynamic>>[
          AppColors.fromColors(
            primaryColor: '#2196F3', // Colors.blue
            secondaryColor: '#1976D2', // Colors.blueAccent
            backgroundColor: '#FFFFFF', // Colors.white
            textColor: '#000000', // Colors.black
            textOnPrimaryColor: '#FFFFFF', // Colors.white
            hintColor: '#9E9E9E', // Colors.grey
            errorColor: '#F44336', // Colors.red
            successColor: '#4CAF50', // Colors.green
            textFieldColor: '#F5F5F5', // Colors.grey.shade100
          ),
        ],
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en', 'US'),
        Locale('ar', 'SA'),
      ],
      translations: Translation(),
      locale: const Locale('en', 'US'),
      fallbackLocale: const Locale('en', 'US'),
      builder: EasyLoading.init(),
      home: Obx(() => _buildThemeAwareHome()),
    );
  }

  Widget _buildThemeAwareHome() {
    final appThemeController = Get.find<AppThemeController>();
    
    // Show theme selector if no theme has been selected yet
    if (!appThemeController.hasSelectedTheme) {
      return const ThemeSelectorScreen();
    }
    
    // Show the selected theme
    switch (appThemeController.currentTheme) {
      case AppTheme.original:
        return const SplashScreen();
      case AppTheme.neocharge:
        // Initialize interface binding for NeoCharge theme
        InterfaceBinding().dependencies();
        return const NeoChargeHomeScreen();
    }
  }
}

/// Theme Selector Screen - Choose between different presentation layers
class ThemeSelectorScreen extends StatelessWidget {
  const ThemeSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Ensure AppThemeController is initialized
    final appThemeController = Get.put(AppThemeController());
    
    return Scaffold(
      backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
      appBar: AppBar(
        title: const Text(
          'Choose Your Theme',
          style: TextStyle(
            color: Color(0xFF07C355), // Brand Primary Color - 02
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Presentation Layer',
              style: TextStyle(
                color: Color(0xFF07C355), // Brand Primary Color - 02
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Choose the UI theme you want to use',
              style: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 32),

            // Original Theme
            _buildThemeCard(
              context,
              title: 'Original MegaPlug',
              subtitle: 'Classic Material Design with light theme',
              icon: Icons.home,
              color: Colors.blue,
              onTap: () {
                print('Setting theme to original');
                appThemeController.setTheme(AppTheme.original);
                Get.back(); // Go back to previous screen
              },
            ),
            const SizedBox(height: 16),

            // NeoCharge Theme
            _buildThemeCard(
              context,
              title: 'NeoCharge',
              subtitle: 'Futuristic neon theme with cyberpunk aesthetics',
              icon: Icons.electric_bolt,
              color: const Color(0xFF07C355), // Brand Primary Color - 02
              onTap: () {
                print('Setting theme to neocharge');
                appThemeController.setTheme(AppTheme.neocharge);
                Get.back(); // Go back to previous screen
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThemeCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF001515).withOpacity(0.5), // Brand Primary Color - 03
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: color.withOpacity(0.3),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 10,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: color,
                size: 32,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Color(0xFFF2F2F2), // Brand Primary Color - 01
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: const Color(0xFFF2F2F2).withOpacity(0.8), // Brand Primary Color - 01
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}

/// NeoCharge Home Screen (extracted from NeoChargePresentationLayer)
class NeoChargeHomeScreen extends StatefulWidget {
  const NeoChargeHomeScreen({super.key});

  @override
  State<NeoChargeHomeScreen> createState() => _NeoChargeHomeScreenState();
}

class _NeoChargeHomeScreenState extends State<NeoChargeHomeScreen> with AutomaticKeepAliveClientMixin {
  int _currentIndex = 0;
  
  @override
  bool get wantKeepAlive => true;

  final List<Widget> _screens = [
    const NeoChargeDashboardScreen(),
    const NeoChargeStationsScreen(),
    const NeoChargeWalletScreen(),
    const NeoChargeChargingScreen(),
    const NeoChargeProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF001515), // Brand Primary Color - 03
          border: Border(
            top: BorderSide(
              color: const Color(0xFF07C355).withOpacity(0.3), // Brand Primary Color - 02
              width: 1,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
          selectedItemColor: const Color(0xFF07C355), // Brand Primary Color - 02
          unselectedItemColor: Colors.grey.shade600,
          elevation: 0,
          selectedFontSize: 12,
          unselectedFontSize: 10,
          iconSize: 28,
          items: const [
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Icon(Icons.dashboard),
              ),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Icon(Icons.electric_bolt),
              ),
              label: 'Stations',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Icon(Icons.account_balance_wallet),
              ),
              label: 'Wallet',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Icon(Icons.charging_station),
              ),
              label: 'Charging',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Icon(Icons.person),
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}