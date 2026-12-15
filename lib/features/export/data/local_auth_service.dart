import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

import '../../../core/errors/app_exception.dart';

enum LocalAuthOutcome {
  authenticated,
  cancelledOrFailed,
}

abstract interface class LocalAuthService {
  Future<LocalAuthOutcome> authenticateOwner();
}

class LocalAuthServiceImpl implements LocalAuthService {
  LocalAuthServiceImpl({LocalAuthentication? localAuth})
      : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  @override
  Future<LocalAuthOutcome> authenticateOwner() async {
    try {
      final isSupported = await _localAuth.isDeviceSupported();
      final canCheckBiometrics = await _localAuth.canCheckBiometrics;

      if (!isSupported && !canCheckBiometrics) {
        throw const AppException(
          'Biometric or device credential authentication is not available on this device.',
          code: 'local_auth_unavailable',
        );
      }

      final didAuthenticate = await _localAuth.authenticate(
        localizedReason:
            'Authenticate to export collected feedback records to CSV.',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );

      return didAuthenticate
          ? LocalAuthOutcome.authenticated
          : LocalAuthOutcome.cancelledOrFailed;
    } on AppException {
      rethrow;
    } on PlatformException catch (e) {
      if (e.code == 'NotAvailable' || e.code == 'NotEnrolled') {
        throw const AppException(
          'No biometric or device lock credential is enrolled on this device.',
          code: 'local_auth_not_enrolled',
        );
      }
      throw AppException(
        e.message ?? 'Local authentication failed.',
        code: e.code,
        cause: e,
      );
    } catch (e) {
      throw AppException(
        'Unable to complete local authentication.',
        code: 'local_auth_error',
        cause: e,
      );
    }
  }
}
