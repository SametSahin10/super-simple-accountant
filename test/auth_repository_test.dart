import 'package:flutter_test/flutter_test.dart';
import 'package:super_simple_accountant/repositories/auth/auth_repository.dart';

void main() {
  group('AuthRepository.generateNonce', () {
    final authRepository = AuthRepository();

    test('generates a nonce of the requested length', () {
      expect(authRepository.generateNonce().length, 32);
      expect(authRepository.generateNonce(16).length, 16);
    });

    test('does not repeat a single character for the entire nonce', () {
      final nonce = authRepository.generateNonce(32);
      final uniqueChars = nonce.split('').toSet();

      expect(uniqueChars.length, greaterThan(1));
    });

    test('generates distinct nonces on consecutive calls', () {
      final first = authRepository.generateNonce();
      final second = authRepository.generateNonce();

      expect(first, isNot(equals(second)));
    });
  });
}
