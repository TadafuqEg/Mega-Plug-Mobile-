import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:megaplug/presentation/interface_controllers/interface_binding.dart';
import 'package:megaplug/presentation/interface_controllers/interface_dashboard_controller.dart';
import 'package:megaplug/presentation/interface_controllers/interface_stations_controller.dart';
import 'package:megaplug/presentation/interface_controllers/interface_wallet_controller.dart';
import 'package:megaplug/presentation/interface_controllers/interface_charging_controller.dart';
import 'package:megaplug/presentation/interface_controllers/interface_profile_controller.dart';
import 'package:megaplug/domain/entities/station_model.dart';
import 'package:megaplug/presentation/common_screens/about_us_screen.dart';
import 'package:megaplug/presentation/common_screens/contact_info_screen.dart';
import 'package:megaplug/presentation/common_screens/contact_us_screen.dart';
import 'package:megaplug/presentation/common_screens/privacy_policy_screen.dart';
import 'package:megaplug/presentation/common_screens/terms_and_conditions_screen.dart';
import 'package:megaplug/presentation/charging_simulator_test_screen.dart';
import 'package:megaplug/megaplug_app.dart';
import 'neocharge_stations_screen.dart';

/// NeoCharge Presentation Layer
/// A futuristic, neon-themed presentation layer using domain interfaces
class NeoChargePresentationLayer extends StatelessWidget {
  const NeoChargePresentationLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return const NeoChargeHomeScreen();
  }
}

/// NeoCharge Home Screen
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
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.electric_bolt),
              label: 'Stations',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.account_balance_wallet),
              label: 'Wallet',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.charging_station),
              label: 'Charging',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

/// NeoCharge Dashboard Screen
class NeoChargeDashboardScreen extends StatelessWidget {
  const NeoChargeDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<InterfaceDashboardController>();
    
    return Scaffold(
      backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
      appBar: AppBar(
        title: const Text(
          'NeoCharge Dashboard',
          style: TextStyle(
            color: Color(0xFF07C355), // Brand Primary Color - 02
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF07C355), // Brand Primary Color - 02
            ),
          );
        }
        
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF07C355).withOpacity(0.1), // Brand Primary Color - 02
                      const Color(0xFFABDB35).withOpacity(0.1), // Brand Primary Color - 04
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF07C355).withOpacity(0.3), // Brand Primary Color - 02
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Welcome to NeoCharge',
                      style: TextStyle(
                        color: Color(0xFFF2F2F2), // Brand Primary Color - 01
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Power up your journey with cyberpunk style',
                      style: TextStyle(
                        color: const Color(0xFFF2F2F2).withOpacity(0.8), // Brand Primary Color - 01
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Quick Actions
              const Text(
                'Quick Actions',
                style: TextStyle(
                  color: Color(0xFFF2F2F2), // Brand Primary Color - 01
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.electric_bolt,
                      title: 'Find Stations',
                      color: const Color(0xFF07C355), // Brand Primary Color - 02
                      onTap: () {
                        // Navigate to stations
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.qr_code_scanner,
                      title: 'Scan QR',
                      color: const Color(0xFFABDB35), // Brand Primary Color - 04
                      onTap: () {
                        // Navigate to QR scanner
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.account_balance_wallet,
                      title: 'Wallet',
                      color: const Color(0xFFF2F2F2), // Brand Primary Color - 01
                      onTap: () {
                        // Navigate to wallet
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildActionCard(
                      icon: Icons.history,
                      title: 'History',
                      color: Colors.purple,
                      onTap: () {
                        // Navigate to history
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: color.withOpacity(0.3),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: color,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// NeoCharge Wallet Screen
class NeoChargeWalletScreen extends StatelessWidget {
  const NeoChargeWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<InterfaceWalletController>();
    
    return Scaffold(
      backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
      appBar: AppBar(
        title: const Text(
          'NeoCharge Wallet',
          style: TextStyle(
            color: Color(0xFF07C355), // Brand Primary Color - 02
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF07C355), // Brand Primary Color - 02
            ),
          );
        }
        
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Balance Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF07C355).withOpacity(0.2), // Brand Primary Color - 02
                      const Color(0xFFABDB35).withOpacity(0.2), // Brand Primary Color - 04
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF07C355).withOpacity(0.3), // Brand Primary Color - 02
                  ),
                ),
                child: Column(
                  children: [
                    const Text(
                      'Current Balance',
                      style: TextStyle(
                        color: Color(0xFFF2F2F2), // Brand Primary Color - 01
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '\$${controller.balance.value.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFF07C355), // Brand Primary Color - 02
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Quick Actions
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => controller.addFunds(50.0),
                      icon: const Icon(Icons.add),
                      label: const Text('Add Funds'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF07C355), // Brand Primary Color - 02
                        foregroundColor: const Color(0xFFF2F2F2), // Brand Primary Color - 01
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => controller.withdrawFunds(25.0),
                      icon: const Icon(Icons.remove),
                      label: const Text('Withdraw'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFABDB35), // Brand Primary Color - 04
                        foregroundColor: const Color(0xFF001515), // Brand Primary Color - 03
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// NeoCharge Charging Screen
class NeoChargeChargingScreen extends StatelessWidget {
  const NeoChargeChargingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<InterfaceChargingController>();
    
    return Scaffold(
      backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
      appBar: AppBar(
        title: const Text(
          'NeoCharge Charging',
          style: TextStyle(
            color: Color(0xFF07C355), // Brand Primary Color - 02
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
        elevation: 0,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF07C355), // Brand Primary Color - 02
            ),
          );
        }
        
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Charging Status
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF07C355).withOpacity(0.1), // Brand Primary Color - 02
                      const Color(0xFFABDB35).withOpacity(0.1), // Brand Primary Color - 04
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: const Color(0xFF07C355).withOpacity(0.3), // Brand Primary Color - 02
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      controller.isCharging.value ? Icons.charging_station : Icons.electric_bolt,
                      color: const Color(0xFF07C355), // Brand Primary Color - 02
                      size: 48,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      controller.isCharging.value ? 'Currently Charging' : 'Ready to Charge',
                      style: const TextStyle(
                        color: Color(0xFFF2F2F2), // Brand Primary Color - 01
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      controller.isCharging.value 
                          ? 'Station: ${controller.currentStation.value}'
                          : 'Scan QR code to start charging',
                      style: TextStyle(
                        color: const Color(0xFFF2F2F2).withOpacity(0.8), // Brand Primary Color - 01
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => controller.scanQRCode('demo_qr_code'),
                      icon: const Icon(Icons.qr_code_scanner),
                      label: const Text('Scan QR Code'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF07C355), // Brand Primary Color - 02
                        foregroundColor: const Color(0xFFF2F2F2), // Brand Primary Color - 01
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => controller.stopCharging(),
                      icon: const Icon(Icons.stop),
                      label: const Text('Stop Charging'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: const Color(0xFFF2F2F2), // Brand Primary Color - 01
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }),
    );
  }
}

/// NeoCharge Profile Screen
class NeoChargeProfileScreen extends StatefulWidget {
  const NeoChargeProfileScreen({super.key});

  @override
  State<NeoChargeProfileScreen> createState() => _NeoChargeProfileScreenState();
}

class _NeoChargeProfileScreenState extends State<NeoChargeProfileScreen> with AutomaticKeepAliveClientMixin {
  final controller = Get.find<InterfaceProfileController>();
  
  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    controller.loadUserProfile();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
      appBar: AppBar(
        title: const Text(
          'NeoCharge Profile',
          style: TextStyle(
            color: Color(0xFF07C355), // Brand Primary Color - 02
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(
              Icons.refresh,
              color: Color(0xFF07C355), // Brand Primary Color - 02
            ),
            onPressed: () {
              controller.loadUserProfile();
            },
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF07C355), // Brand Primary Color - 02
            ),
          );
        }

        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Profile Header
              _buildProfileHeader(),
              
              const SizedBox(height: 24),
              
              // Settings Section
              _buildSettingsSection(),
              
              const SizedBox(height: 24),
              
              // Debug Section
              _buildDebugSection(),
              
              const SizedBox(height: 24),
              
              // Danger Zone
              _buildDangerZone(),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF07C355).withOpacity(0.1), // Brand Primary Color - 02
            const Color(0xFFABDB35).withOpacity(0.1), // Brand Primary Color - 04
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF07C355).withOpacity(0.3), // Brand Primary Color - 02
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: const Color(0xFF07C355).withOpacity(0.2), // Brand Primary Color - 02
            child: const Icon(
              Icons.person,
              size: 40,
              color: Color(0xFF07C355), // Brand Primary Color - 02
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'NeoCharge User',
            style: TextStyle(
              color: Color(0xFFF2F2F2), // Brand Primary Color - 01
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Cyberpunk Charging Enthusiast',
            style: TextStyle(
              color: const Color(0xFFF2F2F2).withOpacity(0.8), // Brand Primary Color - 01
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Settings',
          style: TextStyle(
            color: Color(0xFFF2F2F2), // Brand Primary Color - 01
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        _buildSettingsItem(
          icon: Icons.info_outline,
          title: 'About Us',
          subtitle: 'Learn more about NeoCharge',
          onTap: () => Get.to(() => AboutUsScreen()),
        ),
        _buildSettingsItem(
          icon: Icons.notifications,
          title: 'Notifications',
          subtitle: 'Manage your notification preferences',
          trailing: Switch.adaptive(
            value: true,
            onChanged: (value) {
              // Handle notification toggle
            },
            activeColor: const Color(0xFF07C355), // Brand Primary Color - 02
          ),
        ),
        _buildSettingsItem(
          icon: Icons.language,
          title: 'Language',
          subtitle: 'Select your preferred language',
          onTap: () => _showComingSoonDialog('Language Selection'),
        ),
        _buildSettingsItem(
          icon: Icons.description,
          title: 'Terms and Conditions',
          subtitle: 'Read our terms and conditions',
          onTap: () => Get.to(() => TermsAndConditionsScreen()),
        ),
        _buildSettingsItem(
          icon: Icons.privacy_tip,
          title: 'Privacy Policy',
          subtitle: 'Read our privacy policy',
          onTap: () => Get.to(() => PrivacyPolicyScreen()),
        ),
        _buildSettingsItem(
          icon: Icons.contact_support,
          title: 'Contact Us',
          subtitle: 'Get in touch with our support team',
          onTap: () => Get.to(() => ContactUsScreen()),
        ),
        _buildSettingsItem(
          icon: Icons.contact_phone,
          title: 'Contact Info',
          subtitle: 'View our contact information',
          onTap: () => Get.to(() => ContactInfoScreen()),
        ),
      ],
    );
  }

  Widget _buildDebugSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Debug & Tools',
          style: TextStyle(
            color: Color(0xFFF2F2F2), // Brand Primary Color - 01
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        _buildSettingsItem(
          icon: Icons.palette,
          title: 'Theme Selector',
          subtitle: 'Switch between different themes',
          onTap: () => Get.to(() => ThemeSelectorScreen()),
        ),
        _buildSettingsItem(
          icon: Icons.science,
          title: 'Charging Simulator Test',
          subtitle: 'Test charging functionality',
          onTap: () => Get.to(() => ChargingSimulatorTestScreen()),
        ),
      ],
    );
  }

  Widget _buildDangerZone() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Danger Zone',
          style: TextStyle(
            color: Colors.red,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        _buildSettingsItem(
          icon: Icons.delete_forever,
          title: 'Delete Account',
          subtitle: 'Permanently delete your account',
          textColor: Colors.red,
          onTap: () => _showDeleteAccountDialog(),
        ),
      ],
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    required String subtitle,
    Widget? trailing,
    VoidCallback? onTap,
    Color? textColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF001515).withOpacity(0.5), // Brand Primary Color - 03
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF07C355).withOpacity(0.2), // Brand Primary Color - 02
        ),
      ),
      child: ListTile(
        leading: Icon(
          icon,
          color: textColor ?? const Color(0xFF07C355), // Brand Primary Color - 02
        ),
        title: Text(
          title,
          style: TextStyle(
            color: textColor ?? const Color(0xFFF2F2F2), // Brand Primary Color - 01
            fontWeight: FontWeight.w600,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: const Color(0xFFF2F2F2).withOpacity(0.7), // Brand Primary Color - 01
          ),
        ),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }

  void _showComingSoonDialog(String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
        title: const Text(
          'Coming Soon',
          style: TextStyle(
            color: Color(0xFF07C355), // Brand Primary Color - 02
          ),
        ),
        content: Text(
          '$feature will be available in a future update.',
          style: const TextStyle(
            color: Color(0xFFF2F2F2), // Brand Primary Color - 01
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'OK',
              style: TextStyle(
                color: Color(0xFF07C355), // Brand Primary Color - 02
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF001515), // Brand Primary Color - 03
        title: const Text(
          'Delete Account',
          style: TextStyle(
            color: Colors.red,
          ),
        ),
        content: const Text(
          'Are you sure you want to delete your account? This action cannot be undone.',
          style: TextStyle(
            color: Color(0xFFF2F2F2), // Brand Primary Color - 01
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Color(0xFF07C355), // Brand Primary Color - 02
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showComingSoonDialog('Account Deletion');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: const Color(0xFFF2F2F2), // Brand Primary Color - 01
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
