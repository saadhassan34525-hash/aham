import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class DataSyncService {
  static final DataSyncService _instance = DataSyncService._internal();
  factory DataSyncService() => _instance;
  DataSyncService._internal();

  static const String _prefsKey = 'data_sync_queue_v1';

  final List<_SyncItem> _queue = [];
  bool _isProcessing = false;
  bool _isInitialized = false;

  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;
    _isInitialized = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final stored = prefs.getStringList(_prefsKey) ?? [];
      _queue.addAll(stored.map((s) => _SyncItem.fromJson(json.decode(s))));
    } catch (_) {
      // ignore errors loading queue
    }
  }

  Future<void> _persistQueue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = _queue.map((i) => json.encode(i.toJson())).toList();
      await prefs.setStringList(_prefsKey, data);
    } catch (_) {
      // ignore errors saving queue
    }
  }

  // No-op connector placeholder (Mongo/API can be plugged here later)
  Future<void> _ensureConnected() async {}

  void enqueue(String collectionName, Map<String, dynamic> document, {String action = 'create'}) {
    _queue.add(_SyncItem(collectionName: collectionName, document: document, action: action));
    _persistQueue();
    _processQueue();
  }

  Future<void> _processQueue() async {
    if (_isProcessing) return;
    _isProcessing = true;
    try {
      await _ensureInitialized();
      await _ensureConnected();

      while (_queue.isNotEmpty) {
        final item = _queue.first; // peek
        final ok = await _sendToBackend(item);
        if (ok) {
          _queue.removeAt(0);
          await _persistQueue();
        } else {
          // If backend not available, stop processing for now
          break;
        }
      }
    } finally {
      _isProcessing = false;
    }
  }

  Future<bool> _sendToBackend(_SyncItem item) async {
    // Log-only success to avoid build/runtime issues until backend is wired
    // ignore: avoid_print
    print('[DataSync] (log-only) ${item.action} -> ${item.collectionName}: ${item.document}');
    return true;
  }
}

class _SyncItem {
  final String collectionName;
  final Map<String, dynamic> document;
  final String action; // create | update | delete
  _SyncItem({required this.collectionName, required this.document, required this.action});

  Map<String, dynamic> toJson() => {
    'collectionName': collectionName,
    'document': document,
    'action': action,
  };

  factory _SyncItem.fromJson(Map<String, dynamic> json) => _SyncItem(
    collectionName: json['collectionName'],
    document: Map<String, dynamic>.from(json['document'] ?? {}),
    action: json['action'] ?? 'create',
  );
} 