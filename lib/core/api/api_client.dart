import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Konfigurasi lewat `--dart-define` (PRD §5.2).
/// - `API_BASE_URL`: mis. `https://domain/api/v1`; bawaan emulator Android → `php artisan serve` di host.
/// - `USE_MOCK=true`: memakai [MockRepository] tanpa backend.
class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1',
  );
  static const useMock = bool.fromEnvironment('USE_MOCK');
}

/// Galat API dengan format `{success: false, message, code, errors}` (Arsitektur §6.2).
class ApiException implements Exception {
  const ApiException(this.message, {this.status, this.code, this.errors = const {}});

  final String message;
  final int? status;
  final String? code;
  final Map<String, List<String>> errors;

  /// Tanpa respons server: tanpa koneksi / server tidak terjangkau (HM-35).
  bool get tanpaKoneksi => status == null;
  bool get tidakTerautentikasi => status == 401;
  bool get aksesDitolak => status == 403;

  /// 409: data sudah diputuskan admin lain / transisi tidak sah (BR-61).
  bool get konflik => status == 409;

  /// Pesan validasi pertama, atau pesan umum.
  String get pesanPertama {
    for (final daftar in errors.values) {
      if (daftar.isNotEmpty) return daftar.first;
    }
    return message;
  }

  @override
  String toString() => 'ApiException($status, $code): $message';
}

/// Penyimpanan token Bearer. Token HANYA di secure storage (PRD §5.2).
abstract class TokenStore {
  Future<String?> baca();
  Future<void> simpan(String token);
  Future<void> hapus();
}

class SecureTokenStore implements TokenStore {
  static const _kunci = 'pv_token';
  final _storage = const FlutterSecureStorage();

  @override
  Future<String?> baca() => _storage.read(key: _kunci);

  @override
  Future<void> simpan(String token) => _storage.write(key: _kunci, value: token);

  @override
  Future<void> hapus() => _storage.delete(key: _kunci);
}

/// Klien HTTP `/api/v1`: menyisipkan Bearer, menerjemahkan galat ke [ApiException],
/// dan memanggil [onUnauthorized] pada 401 (token kedaluwarsa/dicabut → layar login).
class ApiClient {
  ApiClient({required this.tokenStore, Dio? dio, this.onUnauthorized})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: ApiConfig.baseUrl,
              connectTimeout: const Duration(seconds: 15),
              receiveTimeout: const Duration(seconds: 30),
              headers: {'Accept': 'application/json'},
            )) {
    _dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
      final token = await tokenStore.baca();
      if (token != null) options.headers['Authorization'] = 'Bearer $token';
      handler.next(options);
    }));
  }

  final Dio _dio;
  final TokenStore tokenStore;
  void Function()? onUnauthorized;

  Future<Map<String, dynamic>> get(String path, {Map<String, dynamic>? query}) =>
      _kirim(() => _dio.get<Object?>(path, queryParameters: query));

  Future<Map<String, dynamic>> post(String path, [Object? data]) =>
      _kirim(() => _dio.post<Object?>(path, data: data));

  Future<Map<String, dynamic>> put(String path, [Object? data]) =>
      _kirim(() => _dio.put<Object?>(path, data: data));

  Future<Map<String, dynamic>> patch(String path, [Object? data]) =>
      _kirim(() => _dio.patch<Object?>(path, data: data));

  /// Unduh berkas dari URL bertanda tangan ke memori (tidak disimpan ke perangkat).
  Future<Uint8List> unduh(String url) async {
    try {
      final r = await _dio.get<List<int>>(url, options: Options(responseType: ResponseType.bytes));
      return Uint8List.fromList(r.data ?? const []);
    } on DioException catch (e) {
      throw _terjemahkan(e);
    }
  }

  Future<Map<String, dynamic>> _kirim(Future<Response<Object?>> Function() panggil) async {
    try {
      final r = await panggil();
      final body = r.data;
      return body is Map<String, dynamic> ? body : <String, dynamic>{};
    } on DioException catch (e) {
      final galat = _terjemahkan(e);
      if (galat.tidakTerautentikasi) {
        await tokenStore.hapus();
        onUnauthorized?.call();
      }
      throw galat;
    }
  }

  static ApiException _terjemahkan(DioException e) {
    final r = e.response;
    if (r == null) {
      return const ApiException('Tidak ada koneksi. Periksa jaringan Anda lalu coba lagi.');
    }
    final body = r.data;
    if (body is Map) {
      final errors = <String, List<String>>{};
      final mentah = body['errors'];
      if (mentah is Map) {
        mentah.forEach((k, v) => errors['$k'] = v is List ? v.map((x) => '$x').toList() : ['$v']);
      }
      return ApiException('${body['message'] ?? 'Terjadi kesalahan.'}',
          status: r.statusCode, code: body['code'] as String?, errors: errors);
    }
    return ApiException('Terjadi kesalahan pada server.', status: r.statusCode);
  }
}
