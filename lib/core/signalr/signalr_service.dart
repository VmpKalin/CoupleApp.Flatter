import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:signalr_netcore/signalr_client.dart';

import 'package:couples_app/core/api/api_client.dart';
import 'package:couples_app/core/api/endpoints.dart';

class SignalRService {
  HubConnection? _hubConnection;
  final FlutterSecureStorage _storage;

  bool _isConnected = false;
  String? _currentCoupleId;

  // Stream controllers for real-time events
  final _eventRequestCreatedController = StreamController<Map<String, dynamic>>.broadcast();
  final _eventRequestUpdatedController = StreamController<Map<String, dynamic>>.broadcast();
  final _calendarEventCreatedController = StreamController<Map<String, dynamic>>.broadcast();
  final _calendarEventUpdatedController = StreamController<Map<String, dynamic>>.broadcast();
  final _appreciationCreatedController = StreamController<Map<String, dynamic>>.broadcast();
  final _conflictCreatedController = StreamController<Map<String, dynamic>>.broadcast();
  final _conflictUpdatedController = StreamController<Map<String, dynamic>>.broadcast();
  final _reminderTriggeredController = StreamController<Map<String, dynamic>>.broadcast();
  final _connectionStateController = StreamController<bool>.broadcast();

  // Public streams
  Stream<Map<String, dynamic>> get onEventRequestCreated => _eventRequestCreatedController.stream;
  Stream<Map<String, dynamic>> get onEventRequestUpdated => _eventRequestUpdatedController.stream;
  Stream<Map<String, dynamic>> get onCalendarEventCreated => _calendarEventCreatedController.stream;
  Stream<Map<String, dynamic>> get onCalendarEventUpdated => _calendarEventUpdatedController.stream;
  Stream<Map<String, dynamic>> get onAppreciationCreated => _appreciationCreatedController.stream;
  Stream<Map<String, dynamic>> get onConflictCreated => _conflictCreatedController.stream;
  Stream<Map<String, dynamic>> get onConflictUpdated => _conflictUpdatedController.stream;
  Stream<Map<String, dynamic>> get onReminderTriggered => _reminderTriggeredController.stream;
  Stream<bool> get onConnectionStateChanged => _connectionStateController.stream;

  bool get isConnected => _isConnected;

  SignalRService(this._storage);

  Future<void> connect(String coupleId) async {
    if (_isConnected && _currentCoupleId == coupleId) return;

    await disconnect();

    final token = await _storage.read(key: 'access_token');
    if (token == null) return;

    final hubUrl = '${Endpoints.baseUrl}${Endpoints.signalRHub}';

    _hubConnection = HubConnectionBuilder()
        .withUrl(
          hubUrl,
          options: HttpConnectionOptions(
            accessTokenFactory: () async => token,
            skipNegotiation: false,
            transport: HttpTransportType.WebSockets,
          ),
        )
        .withAutomaticReconnect(
          retryDelays: [2000, 5000, 10000, 30000],
        )
        .build();

    _registerHandlers();
    _registerConnectionCallbacks();

    try {
      await _hubConnection!.start();
      await _joinGroup(coupleId);
      _currentCoupleId = coupleId;
      _isConnected = true;
      _connectionStateController.add(true);
      if (kDebugMode) {
        print('SignalR: Connected to hub, joined group couple-$coupleId');
      }
    } catch (e) {
      _isConnected = false;
      _connectionStateController.add(false);
      if (kDebugMode) {
        print('SignalR: Connection failed — $e');
      }
    }
  }

  Future<void> disconnect() async {
    if (_hubConnection != null) {
      if (_currentCoupleId != null) {
        try {
          await _hubConnection!.invoke('LeaveGroup', args: ['couple-$_currentCoupleId']);
        } catch (_) {}
      }
      try {
        await _hubConnection!.stop();
      } catch (_) {}
      _hubConnection = null;
    }
    _isConnected = false;
    _currentCoupleId = null;
    _connectionStateController.add(false);
  }

  Future<void> _joinGroup(String coupleId) async {
    await _hubConnection!.invoke('JoinGroup', args: ['couple-$coupleId']);
  }

  void _registerHandlers() {
    final hub = _hubConnection!;

    hub.on('EventRequestCreated', (arguments) {
      final data = _parseArgument(arguments);
      if (data != null) _eventRequestCreatedController.add(data);
    });

    hub.on('EventRequestUpdated', (arguments) {
      final data = _parseArgument(arguments);
      if (data != null) _eventRequestUpdatedController.add(data);
    });

    hub.on('CalendarEventCreated', (arguments) {
      final data = _parseArgument(arguments);
      if (data != null) _calendarEventCreatedController.add(data);
    });

    hub.on('CalendarEventUpdated', (arguments) {
      final data = _parseArgument(arguments);
      if (data != null) _calendarEventUpdatedController.add(data);
    });

    hub.on('AppreciationCreated', (arguments) {
      final data = _parseArgument(arguments);
      if (data != null) _appreciationCreatedController.add(data);
    });

    hub.on('ConflictCreated', (arguments) {
      final data = _parseArgument(arguments);
      if (data != null) _conflictCreatedController.add(data);
    });

    hub.on('ConflictUpdated', (arguments) {
      final data = _parseArgument(arguments);
      if (data != null) _conflictUpdatedController.add(data);
    });

    hub.on('ReminderTriggered', (arguments) {
      final data = _parseArgument(arguments);
      if (data != null) _reminderTriggeredController.add(data);
    });
  }

  void _registerConnectionCallbacks() {
    _hubConnection!.onclose(({error}) {
      _isConnected = false;
      _connectionStateController.add(false);
      if (kDebugMode) {
        print('SignalR: Connection closed — $error');
      }
    });

    _hubConnection!.onreconnecting(({error}) {
      _isConnected = false;
      _connectionStateController.add(false);
      if (kDebugMode) {
        print('SignalR: Reconnecting — $error');
      }
    });

    _hubConnection!.onreconnected(({connectionId}) {
      _isConnected = true;
      _connectionStateController.add(true);
      if (_currentCoupleId != null) {
        _joinGroup(_currentCoupleId!);
      }
      if (kDebugMode) {
        print('SignalR: Reconnected — $connectionId');
      }
    });
  }

  Map<String, dynamic>? _parseArgument(List<Object?>? arguments) {
    if (arguments == null || arguments.isEmpty) return null;
    final first = arguments[0];
    if (first is Map<String, dynamic>) return first;
    if (first is Map) return Map<String, dynamic>.from(first);
    return null;
  }

  void dispose() {
    disconnect();
    _eventRequestCreatedController.close();
    _eventRequestUpdatedController.close();
    _calendarEventCreatedController.close();
    _calendarEventUpdatedController.close();
    _appreciationCreatedController.close();
    _conflictCreatedController.close();
    _conflictUpdatedController.close();
    _reminderTriggeredController.close();
    _connectionStateController.close();
  }
}

// ─── Provider ───

final signalRServiceProvider = Provider<SignalRService>((ref) {
  final storage = ref.watch(flutterSecureStorageProvider);
  final service = SignalRService(storage);
  ref.onDispose(() => service.dispose());
  return service;
});
