import 'package:flutter/material.dart';
import 'package:megaplug/data/services/charging_simulator_service.dart';
import 'package:megaplug/config/helpers/logging_helper.dart';

class ChargingSimulatorTestScreen extends StatefulWidget {
  const ChargingSimulatorTestScreen({super.key});

  @override
  State<ChargingSimulatorTestScreen> createState() => _ChargingSimulatorTestScreenState();
}

class _ChargingSimulatorTestScreenState extends State<ChargingSimulatorTestScreen> {
  final ChargingSimulatorService _simulatorService = ChargingSimulatorService();
  
  // Test state
  bool _isLoading = false;
  String _currentStatus = 'Ready to test';
  Map<String, dynamic>? _currentSession;
  String? _currentSessionId;
  final List<String> _testLogs = [];
  
  // Test parameters
  final TextEditingController _userIdController = TextEditingController(text: '1');
  final TextEditingController _initialBatteryController = TextEditingController(text: '25');
  final TextEditingController _targetBatteryController = TextEditingController(text: '85');
  String _selectedStation = 'station_001';
  int _selectedConnector = 1;
  int _simulationSpeed = 2;

  @override
  void initState() {
    super.initState();
    _addLog('Charging Simulator Test Screen initialized');
    _addLog('Local endpoint: http://192.168.60.37:8000/api/v1/');
  }

  void _addLog(String message) {
    if (mounted) {
      setState(() {
        _testLogs.add('${DateTime.now().toString().substring(11, 19)}: $message');
        // Keep only last 20 logs to prevent memory issues
        if (_testLogs.length > 20) {
          _testLogs.removeAt(0);
        }
      });
    }
    AppLogger.logWithGetX(message);
  }

  Future<void> _testConnection() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
      _currentStatus = 'Testing connection...';
    });
    
    try {
      _addLog('Testing simulator connection...');
      final result = await _simulatorService.testConnection();
      
      if (result.isSuccess()) {
        _addLog('✅ Connection successful');
        setState(() {
          _currentStatus = 'Connected - Ready to test';
        });
      } else {
        _addLog('❌ Connection failed: ${result.getError()}');
        setState(() {
          _currentStatus = 'Connection failed';
        });
      }
    } catch (e) {
      _addLog('❌ Connection error: $e');
      setState(() {
        _currentStatus = 'Connection error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _getStations() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      _addLog('Getting stations...');
      final result = await _simulatorService.getStations();
      
      if (result.isSuccess()) {
        _addLog('✅ Stations retrieved successfully');
      } else {
        _addLog('❌ Failed to get stations: ${result.getError()}');
      }
    } catch (e) {
      _addLog('❌ Error getting stations: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _startSession() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      final userId = int.tryParse(_userIdController.text) ?? 123;
      final initialBattery = int.tryParse(_initialBatteryController.text) ?? 25;
      final targetBattery = int.tryParse(_targetBatteryController.text) ?? 85;
      
      _addLog('Starting session...');
      _addLog('Station: $_selectedStation, Connector: $_selectedConnector');
      _addLog('User: $userId, Battery: $initialBattery% -> $targetBattery%');
      
      final result = await _simulatorService.startSession(
        stationId: _selectedStation,
        connectorId: _selectedConnector,
        userId: userId,
        initialBattery: initialBattery,
        targetBattery: targetBattery,
        simulationSpeed: _simulationSpeed,
      );
      
      if (result.isSuccess()) {
        final response = result.getData();
        final sessionData = response.data;
        if (sessionData != null) {
          _addLog('✅ Session started: ${sessionData.sessionId}');
          setState(() {
            _currentSessionId = sessionData.sessionId;
            _currentSession = sessionData.session;
            _currentStatus = 'Session active';
          });
        } else {
          _addLog('❌ Session data is null');
        }
      } else {
        _addLog('❌ Failed to start session: ${result.getError()}');
      }
    } catch (e) {
      _addLog('❌ Error starting session: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _stopSession() async {
    if (!mounted || _currentSessionId == null) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      _addLog('Stopping session: $_currentSessionId');
      final result = await _simulatorService.stopSession(sessionId: _currentSessionId!);
      
      if (result.isSuccess()) {
        _addLog('✅ Session stopped successfully');
        setState(() {
          _currentSessionId = null;
          _currentSession = null;
          _currentStatus = 'Session completed';
        });
      } else {
        _addLog('❌ Failed to stop session: ${result.getError()}');
      }
    } catch (e) {
      _addLog('❌ Error stopping session: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _getSessionStatus() async {
    if (!mounted || _currentSessionId == null) return;
    
    try {
      _addLog('Getting session status...');
      final result = await _simulatorService.getSessionStatus(sessionId: _currentSessionId!);
      
      if (result.isSuccess()) {
        final responseData = result.getData();
        final sessionData = responseData.data;
        if (sessionData != null) {
          _addLog('✅ Session status: ${sessionData['status']}');
          _addLog('Battery: ${sessionData['current_battery_level']}%');
          _addLog('Energy: ${sessionData['energy_consumed']} kWh');
          _addLog('Cost: \$${sessionData['cost']}');
          
          setState(() {
            _currentSession = sessionData;
          });
        }
      } else {
        _addLog('❌ Failed to get session status: ${result.getError()}');
      }
    } catch (e) {
      _addLog('❌ Error getting session status: $e');
    }
  }

  Future<void> _resetSimulation() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
    });
    
    try {
      _addLog('Resetting simulation...');
      final result = await _simulatorService.resetSimulation();
      
      if (result.isSuccess()) {
        _addLog('✅ Simulation reset successfully');
        setState(() {
          _currentSessionId = null;
          _currentSession = null;
          _currentStatus = 'Simulation reset';
        });
      } else {
        _addLog('❌ Failed to reset simulation: ${result.getError()}');
      }
    } catch (e) {
      _addLog('❌ Error resetting simulation: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Charging Simulator Test'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Status Card
            Container(
              margin: const EdgeInsets.all(16.0),
              child: Card(
                color: _isLoading ? Colors.orange : Colors.green,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Status: $_currentStatus',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      if (_currentSession != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          'Session: ${_currentSession!['status']}',
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          'Battery: ${_currentSession!['current_battery_level']}%',
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          'Energy: ${_currentSession!['energy_consumed']} kWh',
                          style: const TextStyle(color: Colors.white),
                        ),
                        Text(
                          'Cost: \$${_currentSession!['cost']}',
                          style: const TextStyle(color: Colors.white),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            
            // Scrollable content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Test Parameters Card
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Test Parameters',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            
                            // User ID
                            TextField(
                              controller: _userIdController,
                              decoration: const InputDecoration(
                                labelText: 'User ID',
                                border: OutlineInputBorder(),
                              ),
                              keyboardType: TextInputType.number,
                            ),
                            
                            const SizedBox(height: 16),
                            
                    // Station Selection
                    DropdownButtonFormField<String>(
                      initialValue: _selectedStation,
                      decoration: const InputDecoration(
                        labelText: 'Station',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'station_001', child: Text('Station 001 - Downtown Hub')),
                        DropdownMenuItem(value: 'station_002', child: Text('Station 002 - Mall Station')),
                        DropdownMenuItem(value: 'station_003', child: Text('Station 003 - Highway Rest Stop')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedStation = value!;
                          _selectedConnector = 1; // Reset connector
                        });
                      },
                    ),
                            
                            const SizedBox(height: 16),
                            
                            // Connector Selection
                            DropdownButtonFormField<int>(
                              initialValue: _selectedConnector,
                              decoration: const InputDecoration(
                                labelText: 'Connector',
                                border: OutlineInputBorder(),
                              ),
                              items: _getConnectorItems(),
                              onChanged: (value) {
                                setState(() {
                                  _selectedConnector = value!;
                                });
                              },
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Battery Levels
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _initialBatteryController,
                                    decoration: const InputDecoration(
                                      labelText: 'Initial Battery %',
                                      border: OutlineInputBorder(),
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: TextField(
                                    controller: _targetBatteryController,
                                    decoration: const InputDecoration(
                                      labelText: 'Target Battery %',
                                      border: OutlineInputBorder(),
                                    ),
                                    keyboardType: TextInputType.number,
                                  ),
                                ),
                              ],
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // Simulation Speed
                            Row(
                              children: [
                                const Text('Simulation Speed: '),
                                Expanded(
                                  child: Slider(
                                    value: _simulationSpeed.toDouble(),
                                    min: 1,
                                    max: 10,
                                    divisions: 9,
                                    label: '${_simulationSpeed}x',
                                    onChanged: (value) {
                                      setState(() {
                                        _simulationSpeed = value.round();
                                      });
                                    },
                                  ),
                                ),
                                Text('${_simulationSpeed}x'),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Action Buttons
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'Actions',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            
                            // Test Connection Button
                            ElevatedButton(
                              onPressed: _isLoading ? null : _testConnection,
                              child: const Text('Test Connection'),
                            ),
                            
                            const SizedBox(height: 8),
                            
                            // Get Stations Button
                            ElevatedButton(
                              onPressed: _isLoading ? null : _getStations,
                              child: const Text('Get Stations'),
                            ),
                            
                            const SizedBox(height: 8),
                            
                            // Start Session Button
                            ElevatedButton(
                              onPressed: _isLoading ? null : _startSession,
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                              child: const Text('Start Session'),
                            ),
                            
                            const SizedBox(height: 8),
                            
                            // Get Session Status Button
                            ElevatedButton(
                              onPressed: _isLoading || _currentSessionId == null ? null : _getSessionStatus,
                              child: const Text('Get Session Status'),
                            ),
                            
                            const SizedBox(height: 8),
                            
                            // Stop Session Button
                            ElevatedButton(
                              onPressed: _isLoading || _currentSessionId == null ? null : _stopSession,
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                              child: const Text('Stop Session'),
                            ),
                            
                            const SizedBox(height: 8),
                            
                            // Reset Simulation Button
                            ElevatedButton(
                              onPressed: _isLoading ? null : _resetSimulation,
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                              child: const Text('Reset Simulation'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // Test Logs
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Test Logs',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 16),
                            Container(
                              height: 200,
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: ListView.builder(
                                itemCount: _testLogs.length,
                                itemBuilder: (context, index) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 2.0),
                                    child: Text(
                                      _testLogs[index],
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<DropdownMenuItem<int>> _getConnectorItems() {
    switch (_selectedStation) {
      case 'station_001':
        return const [
          DropdownMenuItem(value: 1, child: Text('Connector 1 - AC 22kW')),
          DropdownMenuItem(value: 2, child: Text('Connector 2 - DC 50kW')),
        ];
      case 'station_002':
        return const [
          DropdownMenuItem(value: 1, child: Text('Connector 1 - AC 11kW')),
          DropdownMenuItem(value: 2, child: Text('Connector 2 - AC 22kW')),
          DropdownMenuItem(value: 3, child: Text('Connector 3 - DC 50kW')),
        ];
      case 'station_003':
        return const [
          DropdownMenuItem(value: 1, child: Text('Connector 1 - DC 150kW')),
          DropdownMenuItem(value: 2, child: Text('Connector 2 - DC 150kW')),
        ];
      default:
        return const [
          DropdownMenuItem(value: 1, child: Text('Connector 1')),
        ];
    }
  }

  @override
  void dispose() {
    _userIdController.dispose();
    _initialBatteryController.dispose();
    _targetBatteryController.dispose();
    super.dispose();
  }
}