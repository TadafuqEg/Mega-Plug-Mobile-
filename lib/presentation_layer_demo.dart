import 'package:flutter/material.dart';
import 'package:megaplug/presentation/examples/neocharge_presentation_layer.dart';
import 'package:megaplug/megaplug_app.dart';

/// Demo App showing how to switch between different presentation layers
/// This demonstrates the power of interface-based architecture
class PresentationLayerDemo extends StatelessWidget {
  const PresentationLayerDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Presentation Layer Demo',
      home: const PresentationLayerSelector(),
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
    );
  }
}

/// Screen to select which presentation layer to use
class PresentationLayerSelector extends StatelessWidget {
  const PresentationLayerSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Presentation Layer'),
        backgroundColor: Colors.blue.shade600,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Select a Presentation Layer',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'All layers use the same domain interfaces and have identical functionality, but different designs.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            
            // Original UI
            _buildPresentationLayerCard(
              context,
              title: 'Original UI',
              subtitle: 'Classic MegaPlug design with standard Material Design',
              icon: Icons.home,
              color: Colors.blue,
              onTap: () => _navigateToOriginalUI(context),
            ),
            const SizedBox(height: 16),
            
            // NeoCharge UI
            _buildPresentationLayerCard(
              context,
              title: 'NeoCharge UI',
              subtitle: 'Futuristic neon theme with glowing effects and cyberpunk aesthetics',
              icon: Icons.electric_bolt,
              color: const Color(0xFF00FF88),
              onTap: () => _navigateToNeoChargeUI(context),
            ),
            const SizedBox(height: 40),
            
            // Info Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info, color: Colors.blue.shade600),
                      const SizedBox(width: 8),
                      Text(
                        'Interface-Based Architecture',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    '• All presentation layers use the same domain interfaces\n'
                    '• Same functionality across all UIs\n'
                    '• Different designs and themes\n'
                    '• Easy to create new presentation layers\n'
                    '• Domain layer remains unchanged',
                    style: TextStyle(fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPresentationLayerCard(
    BuildContext context, {
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 30,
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
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: Colors.grey.shade400,
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToOriginalUI(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const MegaPlugApp(),
      ),
    );
  }

  void _navigateToNeoChargeUI(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const NeoChargePresentationLayer(),
      ),
    );
  }
}

/// Main function to run the demo
void main() {
  runApp(const PresentationLayerDemo());
}
