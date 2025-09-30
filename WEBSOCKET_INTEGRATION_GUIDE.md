# Mobile WebSocket Integration Guide

## 🚀 Complete WebSocket Integration for Flutter Mobile App

This guide shows how to integrate the enhanced WebSocket functionality into your existing Flutter mobile app.

## 📁 Files Created/Modified

### **Core Services:**
- `lib/config/clients/websocket/websocket_service.dart` - Enhanced WebSocket service
- `lib/presentation/interface_controllers/realtime_controller.dart` - Real-time controller
- `lib/core/services/realtime_service.dart` - Real-time service manager
- `lib/core/services/login_realtime_service.dart` - Login integration service

### **UI Components:**
- `lib/presentation/widgets/realtime_widgets.dart` - Real-time UI widgets
- `lib/presentation/interface_controllers/bindings/realtime_binding.dart` - Controller binding

### **Example Screens:**
- `lib/presentation/station_details/station_details_screen_realtime.dart` - Enhanced station details
- `lib/presentation/charging_session/charging_session_screen_realtime.dart` - Enhanced charging session

## 🔧 Integration Steps

### **Step 1: Initialize WebSocket on Login**

Add to your login success handler:

```dart
// In your login screen or auth controller
import 'package:megaplug/core/services/login_realtime_service.dart';

// After successful login
await LoginWithRealtimeService.instance.onLoginSuccess();
```

### **Step 2: Add Real-time Controller to App**

Add the binding to your main app:

```dart
// In your main.dart or app initialization
import 'package:megaplug/presentation/interface_controllers/bindings/realtime_binding.dart';

// Add to your GetX bindings
Get.put(RealtimeController());
```

### **Step 3: Use Real-time Widgets in Existing Screens**

#### **Station Details Screen:**
```dart
import 'package:megaplug/presentation/widgets/realtime_widgets.dart';

// Add real-time status indicator
RealtimeStatusIndicator(
  stationId: stationId,
  showConnectionStatus: true,
)

// Add real-time station status widget
RealtimeStationStatusWidget(
  stationId: stationId,
  stationName: stationName,
)
```

#### **Charging Session Screen:**
```dart
import 'package:megaplug/presentation/widgets/realtime_widgets.dart';

// Add real-time charging progress
RealtimeChargingProgressWidget()

// Add real-time balance widget
RealtimeBalanceWidget()
```

### **Step 4: Subscribe to Station Updates**

```dart
// In your station details screen
import 'package:megaplug/presentation/interface_controllers/realtime_controller.dart';

@override
void initState() {
  super.initState();
  if (Get.isRegistered<RealtimeController>()) {
    final controller = Get.find<RealtimeController>();
    controller.subscribeToStation(stationId);
  }
}

@override
void dispose() {
  if (Get.isRegistered<RealtimeController>()) {
    final controller = Get.find<RealtimeController>();
    controller.unsubscribeFromStation(stationId);
  }
  super.dispose();
}
```

### **Step 5: Start/Stop Charging with WebSocket**

```dart
// Start charging
await RealtimeService.instance.startCharging(stationSerial, connectorId);

// Stop charging
await RealtimeService.instance.stopCharging(sessionId);
```

## 🎯 Real-time Features Available

### **✅ Station Status Updates**
- Real-time station availability
- Status changes (Available, InUse, Unavailable)
- Visual indicators with color coding

### **✅ Connector Status Updates**
- Real-time connector availability
- Status changes (Available, InUse, Unavailable)
- Individual connector monitoring

### **✅ Charging Progress Updates**
- Real-time energy consumption
- Live cost calculation
- Meter value updates
- Progress indicators

### **✅ Balance Updates**
- Real-time wallet balance
- Live deduction notifications
- Balance change alerts

### **✅ Charging Session Management**
- Start charging via WebSocket
- Stop charging via WebSocket
- Session status tracking
- Real-time session updates

## 📱 UI Components

### **RealtimeStatusIndicator**
Shows connection status and station/connector status:
```dart
RealtimeStatusIndicator(
  stationId: 1,
  connectorId: 5,
  showConnectionStatus: true,
  showChargingProgress: true,
)
```

### **RealtimeBalanceWidget**
Displays current wallet balance with real-time updates:
```dart
RealtimeBalanceWidget()
```

### **RealtimeChargingProgressWidget**
Shows live charging progress during active sessions:
```dart
RealtimeChargingProgressWidget()
```

### **RealtimeStationStatusWidget**
Displays station status with real-time updates:
```dart
RealtimeStationStatusWidget(
  stationId: 1,
  stationName: 'Downtown Station',
)
```

## 🔄 Message Types Handled

The WebSocket service automatically handles these message types:

- `auth_response` - Authentication confirmation
- `station_status_update` - Station status changes
- `connector_status_update` - Connector status changes
- `charging_started` - Charging session started
- `charging_progress` - Real-time charging progress
- `charging_stopped` - Charging session ended
- `balance_update` - Wallet balance changes
- `ping/pong` - Connection heartbeat

## 🎨 Visual Indicators

### **Connection Status:**
- 🟢 Green: Connected to WebSocket
- 🔴 Red: Disconnected from WebSocket
- 🔄 Sync icon: Real-time updates active

### **Station Status:**
- 🟢 Available: Station is operational
- 🟡 InUse: Station is partially available
- 🔴 Unavailable: Station is offline

### **Charging Progress:**
- ⚡ Lightning icon: Charging in progress
- 💰 Cost display: Real-time cost updates
- 🔋 Energy display: Live energy consumption

## 🛠️ Error Handling

The WebSocket service includes comprehensive error handling:

- **Automatic reconnection** with exponential backoff
- **Connection status monitoring**
- **Graceful degradation** when WebSocket is unavailable
- **Error logging** for debugging

## 📊 Performance Considerations

- **Efficient message routing** to specific streams
- **Minimal UI updates** only when data changes
- **Connection pooling** and heartbeat management
- **Memory management** with proper disposal

## 🧪 Testing

Use the provided test scripts to verify functionality:

```bash
# Test WebSocket functionality
php test_mobile_websocket_simple.php

# Test Flutter integration
cd mp-mobile
dart test_mobile_websocket_realtime.dart
```

## 🚀 Production Deployment

### **Security:**
- Use WSS (WebSocket Secure) in production
- Implement proper token validation
- Add rate limiting for connections

### **Monitoring:**
- Monitor connection stability
- Track message delivery rates
- Log connection errors

## 📝 Example Integration

Here's a complete example of integrating real-time functionality into an existing screen:

```dart
class MyStationScreen extends StatefulWidget {
  final int stationId;
  
  const MyStationScreen({Key? key, required this.stationId}) : super(key: key);
  
  @override
  State<MyStationScreen> createState() => _MyStationScreenState();
}

class _MyStationScreenState extends State<MyStationScreen> {
  RealtimeController? _realtimeController;
  
  @override
  void initState() {
    super.initState();
    _initializeRealtime();
  }
  
  void _initializeRealtime() {
    if (Get.isRegistered<RealtimeController>()) {
      _realtimeController = Get.find<RealtimeController>();
      _realtimeController!.subscribeToStation(widget.stationId);
    }
  }
  
  @override
  void dispose() {
    if (_realtimeController != null) {
      _realtimeController!.unsubscribeFromStation(widget.stationId);
    }
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Station ${widget.stationId}'),
        actions: [
          // Real-time status indicator
          if (_realtimeController != null)
            RealtimeStatusIndicator(
              stationId: widget.stationId,
              showConnectionStatus: true,
            ),
        ],
      ),
      body: Column(
        children: [
          // Real-time balance
          RealtimeBalanceWidget(),
          
          // Station status
          if (_realtimeController != null)
            RealtimeStationStatusWidget(
              stationId: widget.stationId,
              stationName: 'My Station',
            ),
          
          // Charging progress (if charging)
          RealtimeChargingProgressWidget(),
          
          // Your existing content...
        ],
      ),
    );
  }
}
```

## ✅ Benefits

- **Real-time updates** without polling
- **Better user experience** with live data
- **Reduced server load** with WebSocket connections
- **Instant notifications** for status changes
- **Live charging progress** during sessions
- **Real-time balance updates** for payments

The WebSocket integration provides a seamless, real-time experience for your mobile app users! 🎉

