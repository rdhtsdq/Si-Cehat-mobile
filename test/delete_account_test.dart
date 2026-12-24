import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:si_cehat_mobile/core/api/api_client.dart';
import 'package:si_cehat_mobile/core/api/api_constants.dart';
import 'package:si_cehat_mobile/core/theme/app_theme.dart';
import 'package:si_cehat_mobile/providers/app_providers.dart';
import 'package:si_cehat_mobile/screens/auth/login_screen.dart';
import 'package:si_cehat_mobile/screens/profile/delete_account_sheet.dart';
import 'package:si_cehat_mobile/screens/profile/profile_select_screen.dart';

class _FakeApiClient implements ApiClient {
  String? token;
  Map<String, dynamic>? guardianData;
  String? lastDeletePath;
  Map<String, dynamic>? lastDeleteBody;
  int clearAuthCalls = 0;
  ApiResponse nextDeleteResponse = ApiResponse.success({'deleted': true});
  ApiResponse nextGetResponse = ApiResponse.success({
    'guardian': {'id': 1, 'name': 'Ibu Sari', 'email': 'sari@example.com'},
  });

  @override
  Future<String?> getToken() async => token;

  @override
  Future<void> saveToken(String token) async {
    this.token = token;
  }

  @override
  Future<void> saveGuardianData(Map<String, dynamic> data) async {
    guardianData = data;
  }

  @override
  Future<Map<String, dynamic>?> getSavedGuardianData() async => guardianData;

  @override
  Future<void> clearAuth() async {
    clearAuthCalls++;
    token = null;
    guardianData = null;
  }

  @override
  Future<ApiResponse> delete(String path, {Map<String, dynamic>? body}) async {
    lastDeletePath = path;
    lastDeleteBody = body;
    return nextDeleteResponse;
  }

  @override
  Future<ApiResponse> get(
    String path, {
    Map<String, String>? queryParams,
  }) async {
    return nextGetResponse;
  }

  @override
  Future<ApiResponse> patch(String path, {Map<String, dynamic>? body}) async {
    return ApiResponse.success({});
  }

  @override
  Future<ApiResponse> post(String path, {Map<String, dynamic>? body}) async {
    return ApiResponse.success({});
  }

  @override
  Future<ApiResponse> put(String path, {Map<String, dynamic>? body}) async {
    return ApiResponse.success({});
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthProvider.deleteAccount', () {
    test('rejects empty password without calling backend', () async {
      SharedPreferences.setMockInitialValues({'is_logged_in': true});
      final fakeApi = _FakeApiClient()..token = 'jwt-token';
      final auth = AuthProvider(apiClient: fakeApi);
      await auth.ensureInitialized();

      final result = await auth.deleteAccount(password: '   ');

      expect(result['success'], isFalse);
      expect(fakeApi.lastDeletePath, isNull);
      expect(auth.isLoggedIn, isTrue);
    });

    test('calls DELETE /api/auth/account and clears session on success', () async {
      SharedPreferences.setMockInitialValues({'is_logged_in': true});
      final fakeApi = _FakeApiClient()
        ..token = 'jwt-token'
        ..nextDeleteResponse = ApiResponse.success({'message': 'Deleted'});
      final auth = AuthProvider(apiClient: fakeApi);
      await auth.ensureInitialized();
      expect(auth.isLoggedIn, isTrue);

      final result = await auth.deleteAccount(password: 'Rahasia1!');

      expect(result['success'], isTrue);
      expect(fakeApi.lastDeletePath, ApiConstants.authDeleteAccount);
      expect(fakeApi.lastDeleteBody, {'password': 'Rahasia1!'});
      expect(fakeApi.clearAuthCalls, 1);
      expect(auth.isLoggedIn, isFalse);
      expect(auth.currentUserEmail, isNull);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('is_logged_in'), isFalse);
      expect(prefs.getBool('is_demo_mode'), isFalse);
    });

    test('preserves session when backend rejects wrong password', () async {
      SharedPreferences.setMockInitialValues({'is_logged_in': true});
      final fakeApi = _FakeApiClient()
        ..token = 'jwt-token'
        ..nextDeleteResponse = ApiResponse.failure(
          'Password tidak sesuai',
          statusCode: 401,
        );
      final auth = AuthProvider(apiClient: fakeApi);
      await auth.ensureInitialized();

      final result = await auth.deleteAccount(password: 'salah');

      expect(result['success'], isFalse);
      expect(result['message'], 'Password tidak sesuai');
      expect(fakeApi.clearAuthCalls, 0);
      expect(auth.isLoggedIn, isTrue);
    });

    test('handles demo mode locally without calling backend', () async {
      SharedPreferences.setMockInitialValues({
        'is_logged_in': true,
        'is_demo_mode': true,
      });
      final fakeApi = _FakeApiClient();
      final auth = AuthProvider(apiClient: fakeApi);
      await auth.ensureInitialized();
      expect(auth.isDemoMode, isTrue);

      final result = await auth.deleteAccount();

      expect(result['success'], isTrue);
      expect(fakeApi.lastDeletePath, isNull);
      expect(auth.isLoggedIn, isFalse);
      expect(auth.isDemoMode, isFalse);
    });
  });

  group('DeleteAccountSheet & ProfileSelectScreen', () {
    testWidgets('opens sheet from ProfileSelectScreen, validates & deletes account', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'is_logged_in': true});
      final fakeApi = _FakeApiClient()
        ..token = 'jwt-token'
        ..nextDeleteResponse = ApiResponse.failure(
          'Password salah',
          statusCode: 401,
        );
      final auth = AuthProvider(apiClient: fakeApi);
      await auth.ensureInitialized();

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith((ref) => auth),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const ProfileSelectScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open DeleteAccountSheet from ProfileSelectScreen.
      final trigger = find.text('Hapus Akun');
      await tester.ensureVisible(trigger);
      await tester.tap(trigger);
      await tester.pumpAndSettle();

      expect(find.text('Hapus Akun Permanen'), findsOneWidget);
      expect(find.text('Konfirmasi Password'), findsOneWidget);

      // Empty password shows inline validation error.
      final confirmButton = find.widgetWithText(FilledButton, 'Hapus Akun');
      await tester.tap(confirmButton);
      await tester.pump();
      expect(find.text('Password wajib diisi untuk konfirmasi'), findsOneWidget);

      // Wrong password shows server error inside sheet.
      await tester.enterText(find.byType(TextField), 'Salah1!');
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();
      expect(find.text('Password salah'), findsOneWidget);
      expect(find.byType(DeleteAccountSheet), findsOneWidget);

      // Valid password deletes account and navigates to LoginScreen.
      fakeApi.nextDeleteResponse = ApiResponse.success({'deleted': true});
      await tester.enterText(find.byType(TextField), 'Benar1!');
      await tester.tap(confirmButton);
      await tester.pumpAndSettle();

      expect(fakeApi.lastDeletePath, ApiConstants.authDeleteAccount);
      expect(fakeApi.lastDeleteBody, {'password': 'Benar1!'});
      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.text('Akun Anda telah dihapus permanen.'), findsOneWidget);
    });

    testWidgets('renders DeleteAccountSheet without overflow at 360px and 1.3x text scale', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'is_logged_in': true});
      final fakeApi = _FakeApiClient()..token = 'jwt-token';
      final auth = AuthProvider(apiClient: fakeApi);
      await auth.ensureInitialized();

      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authProvider.overrideWith((ref) => auth),
          ],
          child: MaterialApp(
            theme: AppTheme.lightTheme,
            home: const Scaffold(body: DeleteAccountSheet()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
