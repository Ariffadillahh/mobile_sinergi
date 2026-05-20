import 'dart:convert';
import 'package:http/http.dart' as http;
import 'dart:io';

class AuthService {
  static const String baseUrl = 'http://10.0.2.2:8000/api';

  Future<Map<String, dynamic>> signIn(String email, String password) async {
    final url = Uri.parse('$baseUrl/auth/login');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'username_or_email': email, 'password': password}),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return responseData;
      } else {
        throw Exception(responseData['message'] ?? 'Gagal login ke server');
      }
    } catch (e) {
      throw Exception('Koneksi bermasalah: $e');
    }
  }

  Future<bool> register({
    required String fullName,
    required String username,
    required String personalNumber,
    required String email,
    required String password,
    required File photo,
  }) async {
    final url = Uri.parse('$baseUrl/auth/register');

    try {
      var request = http.MultipartRequest('POST', url);

      request.headers.addAll({'Accept': 'application/json'});
      request.fields['FullName'] = fullName;
      request.fields['username'] = username;
      request.fields['personal_number'] = personalNumber;
      request.fields['email'] = email;
      request.fields['password'] = password;

      var pic = await http.MultipartFile.fromPath('photo', photo.path);
      request.files.add(pic);

      var streamedResponse = await request.send();
      var response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        final Map<String, dynamic> responseData = jsonDecode(response.body);
        throw Exception(responseData['message'] ?? 'Gagal mendaftar');
      }
    } catch (e) {
      throw Exception('Koneksi bermasalah: $e');
    }
  }

  Future<bool> verifyOtp(String email, String otp) async {
    final url = Uri.parse('$baseUrl/auth/register/verify-otp');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'otp': otp}),
      );

      if (response.statusCode == 200) return true;

      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'OTP Salah atau Invalid');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<bool> resendRegistrationOtp(String email) async {
    final url = Uri.parse('$baseUrl/auth/register/resend-otp');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email}),
      );

      if (response.statusCode == 200) return true;

      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Gagal mengirim ulang OTP');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<bool> sendPasswordResetOtp(
    String usernameOrEmail,
    String newPassword,
  ) async {
    final url = Uri.parse('$baseUrl/auth/forget-password/send-otp');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'username_or_email': usernameOrEmail,
          'new_password': newPassword,
        }),
      );

      if (response.statusCode == 200) return true;
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Gagal memproses permintaan');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<bool> verifyOtpForgetPassword(String email, String otp) async {
    final url = Uri.parse('$baseUrl/auth/forget-password/verify-otp');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email, 'otp': otp}),
      );

      if (response.statusCode == 200) return true;
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'OTP Salah');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<bool> resendOtpForgetPassword(String email) async {
    final url = Uri.parse('$baseUrl/auth/forget-password/resend-otp');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({'email': email}),
      );

      if (response.statusCode == 200) return true;
      final data = jsonDecode(response.body);
      throw Exception(data['message'] ?? 'Gagal mengirim ulang OTP');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<void> logout(String token) async {
    final url = Uri.parse('$baseUrl/logout');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        print(
          'Catatan: Gagal menghapus token di server (mungkin sudah expired/koneksi putus)',
        );
      }
    } catch (e) {
      print('Koneksi bermasalah saat mencoba logout di server: $e');
    }
  }
}
