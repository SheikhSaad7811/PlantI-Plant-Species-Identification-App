import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:leafspec/constants.dart';

class PasswordResetService {
  /// Request password reset for an email address
  /// Returns true if request was successful (200), false otherwise
  Future<Map<String, dynamic>> requestPasswordReset(String email) async {
    try {
      final url = Uri.parse('${Constants.ip}/forgot_password');

      print('🔄 Sending password reset request to: $url');
      print('📧 Email: $email');

      final response = await http
          .post(
            url,
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode(<String, String>{
              'email': email,
            }),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => http.Response(
              jsonEncode({'error': 'Request timeout. Backend not responding.'}),
              408,
            ),
          );

      print('✅ Reset request response code: ${response.statusCode}');
      print('📋 Reset request response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message':
              jsonDecode(response.body)['message'] ?? 'Email sent successfully'
        };
      } else if (response.statusCode == 408) {
        return {
          'success': false,
          'message':
              'Backend server not responding. Please check:\n1. Is your Flask backend running?\n2. Is Constants.ip correct?'
        };
      } else {
        try {
          final errorBody = jsonDecode(response.body);
          return {
            'success': false,
            'message': errorBody['error'] ??
                'Failed to request reset (${response.statusCode})'
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Server error: ${response.statusCode}'
          };
        }
      }
    } catch (error) {
      print('❌ Error requesting password reset: $error');
      return {
        'success': false,
        'message':
            'Network error: $error\n\nMake sure your Flask backend is running at ${Constants.ip}'
      };
    }
  }

  /// Reset password using token and new password
  /// Returns true if reset was successful, false otherwise
  Future<Map<String, dynamic>> resetPassword(
      String token, String newPassword) async {
    try {
      final url = Uri.parse('${Constants.ip}/reset_password');

      print('🔄 Sending password reset with token');
      print('🔐 Token: ${token.substring(0, 20)}...');

      final response = await http
          .post(
            url,
            headers: <String, String>{
              'Content-Type': 'application/json; charset=UTF-8',
            },
            body: jsonEncode(<String, String>{
              'token': token,
              'new_password': newPassword,
            }),
          )
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () => http.Response(
              jsonEncode({'error': 'Request timeout. Backend not responding.'}),
              408,
            ),
          );

      print('✅ Reset password response code: ${response.statusCode}');
      print('📋 Reset password response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': jsonDecode(response.body)['message'] ??
              'Password reset successfully'
        };
      } else if (response.statusCode == 408) {
        return {'success': false, 'message': 'Backend server not responding'};
      } else {
        try {
          final errorBody = jsonDecode(response.body);
          return {
            'success': false,
            'message': errorBody['error'] ?? 'Failed to reset password'
          };
        } catch (e) {
          return {
            'success': false,
            'message': 'Server error: ${response.statusCode}'
          };
        }
      }
    } catch (error) {
      print('❌ Error resetting password: $error');
      return {'success': false, 'message': 'Network error: $error'};
    }
  }
}
