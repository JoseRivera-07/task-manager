import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

// Provider que expone la instancia de LocalAuthentication globalmente
// La separamos para poder mockearla en tests fácilmente
final localAuthProvider = Provider<LocalAuthentication>((ref) {
  return LocalAuthentication();
});

// Provider que verifica si el dispositivo soporta biometría
// FutureProvider porque es una operación async
final biometricAvailableProvider = FutureProvider<bool>((ref) async {
  final auth = ref.read(localAuthProvider);

  // canCheckBiometrics verifica si el hardware existe
  final canCheck = await auth.canCheckBiometrics;

  // isDeviceSupported verifica si el dispositivo soporta auth local
  final isSupported = await auth.isDeviceSupported();

  return canCheck && isSupported;
});

// Clase que maneja la lógica de autenticación biométrica
class BiometricService {
  final LocalAuthentication _auth;

  BiometricService(this._auth);

  // Solicita autenticación biométrica al usuario
  // Retorna true si se autenticó correctamente, false si canceló o falló
  Future<bool> authenticate({required String reason}) async {
    try {
      final biometrics = await _auth.getAvailableBiometrics();
      print('Biométricos disponibles: $biometrics');

      final result = await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          // En Samsung funciona mejor con biometricOnly: true
          // cuando hay biométricos confirmados disponibles
          biometricOnly: true,
          stickyAuth: false,
        ),
      );

      print('Resultado autenticación: $result');
      return result;
    } catch (e) {
      print('Error biométrico: $e');
      return false;
    }
  }
}

// Provider del servicio biométrico
final biometricServiceProvider = Provider<BiometricService>((ref) {
  final auth = ref.read(localAuthProvider);
  return BiometricService(auth);
});
