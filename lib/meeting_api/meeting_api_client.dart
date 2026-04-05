import 'package:dio/dio.dart';
import 'package:meeting/config/app_config.dart';
import 'package:meeting/meeting_api/join_info.dart';

/// REST client for assessment `POST /meetings` (JSON body).
class MeetingApiClient {
  MeetingApiClient({Dio? dio, String? baseUrl, String? apiKey})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
              connectTimeout: const Duration(seconds: 20),
              receiveTimeout: const Duration(seconds: 30),
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            ),
          ),
      _apiKey = apiKey ?? AppConfig.assessmentApiKey {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_apiKey.isNotEmpty) {
            options.headers['x-api-key'] = _apiKey;
          }
          handler.next(options);
        },
      ),
    );
  }

  final Dio _dio;
  final String _apiKey;

  Future<JoinInfo> createMeetingAsAgent() async {
    final data = await _post({'type': 'agent'});
    return JoinInfo.fromAssessmentResponse(data);
  }

  Future<JoinInfo> createClientAttendee(String meetingId) async {
    final data = await _post({
      'type': 'client',
      'meeting_id': meetingId,
    });
    return JoinInfo.fromAssessmentResponse(data);
  }

  Future<JoinInfo> createAgentAttendee(String meetingId) async {
    final data = await _post({
      'type': 'agent',
      'meeting_id': meetingId,
    });
    return JoinInfo.fromAssessmentResponse(data);
  }

  Future<Map<String, dynamic>> _post(Map<String, dynamic> body) async {
    if (_apiKey.isEmpty) {
      throw MeetingApiException(
        'Missing ASSESSMENT_API_KEY. Pass --dart-define=ASSESSMENT_API_KEY=your_key',
      );
    }
    try {
      final response = await _dio.post<Map<String, dynamic>>('/meetings', data: body);
      final map = response.data;
      if (map == null) {
        throw MeetingApiException('Empty response body', statusCode: response.statusCode);
      }
      if (map['status'] == 'error') {
        throw MeetingApiException(
          map['message']?.toString() ?? 'API error',
          statusCode: response.statusCode,
        );
      }
      return map;
    } on DioException catch (e) {
      final msg = e.response?.data is Map
          ? (e.response!.data as Map)['message']?.toString()
          : e.message;
      throw MeetingApiException(
        msg ?? e.message ?? 'Network error',
        statusCode: e.response?.statusCode,
      );
    }
  }
}
