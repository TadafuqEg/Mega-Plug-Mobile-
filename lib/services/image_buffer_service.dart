import 'package:megaplug/config/helpers/logging_helper.dart';

/// Service to manage image buffers and prevent buffer overflow issues
class ImageBufferService {
  static final ImageBufferService _instance = ImageBufferService._internal();
  factory ImageBufferService() => _instance;
  ImageBufferService._internal();

  final Set<String> _activeBuffers = {};
  final int _maxBuffers = 3;

  /// Check if a buffer can be acquired
  bool canAcquireBuffer(String bufferId) {
    final canAcquire = _activeBuffers.length < _maxBuffers;
    AppLogger.logWithGetX('📷 Buffer check: $bufferId - ${canAcquire ? 'Available' : 'Limit reached'} (${_activeBuffers.length}/$_maxBuffers)');
    return canAcquire;
  }

  /// Acquire a buffer
  bool acquireBuffer(String bufferId) {
    if (canAcquireBuffer(bufferId)) {
      _activeBuffers.add(bufferId);
      AppLogger.logWithGetX('📷 Buffer acquired: $bufferId (${_activeBuffers.length}/$_maxBuffers)');
      return true;
    }
    AppLogger.logWithGetX('📷 Buffer limit reached, cannot acquire: $bufferId');
    return false;
  }

  /// Release a buffer
  void releaseBuffer(String bufferId) {
    if (_activeBuffers.remove(bufferId)) {
      AppLogger.logWithGetX('📷 Buffer released: $bufferId (${_activeBuffers.length}/$_maxBuffers)');
    } else {
      AppLogger.logWithGetX('📷 Buffer not found for release: $bufferId');
    }
  }

  /// Release all buffers
  void releaseAllBuffers() {
    AppLogger.logWithGetX('📷 Releasing all buffers: ${_activeBuffers.length}');
    _activeBuffers.clear();
  }

  /// Get current buffer count
  int get activeBufferCount => _activeBuffers.length;
  
  /// Get max buffer limit
  int get maxBuffers => _maxBuffers;
  
  /// Get list of active buffer IDs
  List<String> get activeBufferIds => _activeBuffers.toList();

  /// Log current buffer status
  void logBufferStatus() {
    AppLogger.logWithGetX('📷 Buffer Status: ${_activeBuffers.length}/$_maxBuffers');
    AppLogger.logWithGetX('📷 Active buffers: ${_activeBuffers.join(', ')}');
  }
}
