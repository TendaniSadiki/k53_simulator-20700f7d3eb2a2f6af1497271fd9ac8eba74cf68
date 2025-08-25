import 'dart:developer' as developer;
import 'package:dio/dio.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';

class AIService {
  static const String _emulatorHost = '10.0.2.2';
  static const String _physicalDeviceHost = '192.168.0.151';
  final String _model = 'deepseek-coder:1.3b';
  String? _currentSessionId;
  final Dio dio;
  late String _baseUrl;

  AIService({required this.dio}) {
    _baseUrl = Platform.isAndroid
        ? 'http://$_emulatorHost:3000' // Default to emulator for Android
        : 'http://127.0.0.1:3000'; // Default to localhost for other platforms
    
    // Set default timeouts for all requests
    dio.options.connectTimeout = const Duration(seconds: 30);
    dio.options.receiveTimeout = const Duration(seconds: 30);
    dio.options.sendTimeout = const Duration(seconds: 30);
  }

  Future<void> _detectDeviceType() async {
    try {
      final deviceInfo = DeviceInfoPlugin();
      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        if (androidInfo.isPhysicalDevice) {
          _baseUrl = 'http://$_physicalDeviceHost:3000';
        }
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        if (iosInfo.isPhysicalDevice) {
          _baseUrl = 'http://$_physicalDeviceHost:3000';
        }
      }
      developer.log('Using backend URL: $_baseUrl', name: 'AIService');
    } catch (e) {
      developer.log('Error detecting device type: $e', name: 'AIService');
    }
  }

  Future<String> startSession() async {
    await _detectDeviceType();
    developer.log('Starting new session...', name: 'AIService');
    if (_currentSessionId != null) {
      developer.log('Ending existing session: $_currentSessionId', name: 'AIService');
      await endSession();
    }
    
    try {
      final response = await dio.post(
        '$_baseUrl/api/sessions',
        data: {},
        options: Options(
          sendTimeout: const Duration(seconds: 30),
        ));

      if (response.statusCode == 200) {
        _currentSessionId = response.data['sessionId'];
        developer.log('Session started successfully: $_currentSessionId', name: 'AIService');
        return _currentSessionId!;
      } else {
        final error = 'Failed to start session: ${response.statusCode}';
        developer.log(error, name: 'AIService');
        throw Exception(error);
      }
    } catch (e, stackTrace) {
      developer.log('Failed to start session: $e',
        name: 'AIService',
        error: e,
        stackTrace: stackTrace
      );
      throw Exception('Failed to start session: $e');
    }
  }

  Future<String> sendMessage(String message) async {
    if (_currentSessionId == null) {
      developer.log('No active session - starting new one', name: 'AIService');
      await startSession();
    }
    developer.log('Sending message to session $_currentSessionId: "$message"', name: 'AIService');
    
    try {
      final response = await dio.post(
        '$_baseUrl/api/ollama/chat',
        options: Options(
          sendTimeout: const Duration(seconds: 30),
        ),
        data: {
          'sessionId': _currentSessionId,
          'message': message,
          'model': _model,
        },
      );

      if (response.statusCode == 200) {
        final responseData = response.data;
        final aiResponse = responseData['response'] ??
               responseData['message']?.toString() ??
               responseData['text']?.toString() ??
               responseData['content']?.toString() ??
               responseData.toString();
        developer.log('Received AI response: ${aiResponse.length > 50 ? aiResponse.substring(0, 50) + "..." : aiResponse}',
          name: 'AIService'
        );
        return aiResponse;
      } else {
        final error = 'API error: ${response.statusCode} ${response.data}';
        developer.log(error, name: 'AIService');
        throw Exception(error);
      }
    } catch (e, stackTrace) {
      developer.log('Failed to send message: $e',
        name: 'AIService',
        error: e,
        stackTrace: stackTrace
      );
      throw Exception('Failed to send message: $e');
    }
  }

  Future<void> endSession() async {
    if (_currentSessionId == null) return;
    developer.log('Ending session: $_currentSessionId', name: 'AIService');

    try {
      await dio.delete(
        '$_baseUrl/api/sessions/$_currentSessionId',
        options: Options(
          sendTimeout: const Duration(seconds: 30),
        ),
      );
    } catch (e, stackTrace) {
      developer.log('Error ending session: $e',
        name: 'AIService',
        error: e,
        stackTrace: stackTrace
      );
    } finally {
      _currentSessionId = null;
      developer.log('Session ended', name: 'AIService');
    }
  }
}