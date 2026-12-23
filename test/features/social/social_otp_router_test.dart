import 'package:bicimad_social/app/providers.dart';
import 'package:bicimad_social/app/router.dart';
import 'package:bicimad_social/features/social/application/social_auth_controller.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('la demo abre Mi Perfil y permite navegar sin registro social', () {
    for (final status in SocialAuthStatus.values) {
      String? redirect(String path) => resolveAppRedirect(
        location: path,
        authGateStatus: AuthGateStatus.authenticated,
        needsDisplayName: false,
        socialStatus: status,
        isDemo: true,
      );
      expect(redirect('/login'), '/general');
      expect(redirect('/'), '/general');
      expect(redirect('/wrapped/2026'), isNull);
    }
  });
  test('restauracion social permanece en la pantalla neutra', () {
    expect(
      resolveAppRedirect(
        location: '/',
        authGateStatus: AuthGateStatus.authenticated,
        needsDisplayName: false,
        socialStatus: SocialAuthStatus.initializing,
      ),
      isNull,
    );
  });

  test('otp pendiente conserva su ruta durante reinicializacion MPass', () {
    expect(
      resolveAppRedirect(
        location: '/social-otp',
        authGateStatus: AuthGateStatus.initializing,
        needsDisplayName: false,
        socialStatus: SocialAuthStatus.otpPending,
      ),
      isNull,
    );
  });

  test('otp pendiente recupera su ruta tras reconstruir el router', () {
    expect(
      resolveAppRedirect(
        location: '/',
        authGateStatus: AuthGateStatus.authenticated,
        needsDisplayName: false,
        socialStatus: SocialAuthStatus.otpPending,
      ),
      '/social-otp',
    );
    expect(
      resolveAppRedirect(
        location: '/general',
        authGateStatus: AuthGateStatus.sessionRecoveryError,
        needsDisplayName: false,
        socialStatus: SocialAuthStatus.verifyingOtp,
      ),
      '/social-otp',
    );
  });

  test('un cierre MPass real prevalece sobre un challenge antiguo', () {
    expect(
      resolveAppRedirect(
        location: '/social-otp',
        authGateStatus: AuthGateStatus.unauthenticated,
        needsDisplayName: false,
        socialStatus: SocialAuthStatus.otpPending,
      ),
      '/login',
    );
  });
}
