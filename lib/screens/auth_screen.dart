import 'dart:async';
import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:super_simple_accountant/analytics/analytics_providers.dart';
import 'package:super_simple_accountant/analytics_events.dart';
import 'package:super_simple_accountant/exceptions.dart';
import 'package:super_simple_accountant/extensions.dart';
import 'package:super_simple_accountant/repositories/auth/auth_repository.dart';
import 'package:super_simple_accountant/state/providers.dart';
import 'package:super_simple_accountant/widgets/auth/custom_sign_in_with_apple_button.dart';
import 'package:super_simple_accountant/widgets/auth/sign_in_with_google_button.dart';

class AuthScreen extends ConsumerWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 8),
              const Text(
                "Let's set up your account",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SvgPicture.asset(
                    'assets/illustrations/auth.svg',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              if (Platform.isIOS) ...[
                CustomSignInWithAppleButton(
                  onPressed: () => _performSignIn(
                    context: context,
                    ref: ref,
                    providerName: 'apple',
                    progressMessage: 'Signing in with Apple...',
                    signInAction: (repo, user) => repo.signInWithApple(user),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              SignInWithGoogleButton(
                onPressed: () => _performSignIn(
                  context: context,
                  ref: ref,
                  providerName: 'google',
                  progressMessage: 'Signing in with Google...',
                  signInAction: (repo, user) => repo.signInWithGoogle(user),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _performSignIn({
    required BuildContext context,
    required WidgetRef ref,
    required String providerName,
    required String progressMessage,
    required Future<String?> Function(AuthRepository repo, User? user)
        signInAction,
  }) async {
    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final authRepository = AuthRepository();

    context.showProgressDialog(text: progressMessage);

    String? result;
    Object? signInError;

    try {
      final user = await ref.read(userStreamProvider.future);
      result = await signInAction(authRepository, user);
    } catch (error) {
      signInError = error;
    } finally {
      if (navigator.canPop()) {
        navigator.pop();
      }
    }

    if (signInError != null) {
      final message = signInError is EmailAlreadyInUseException
          ? 'This email is already linked to another account.'
          : 'Sign-in could not be completed. Please try again.';

      scaffoldMessenger.showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    if (result == null) return;

    final analytics = ref.read(analyticsServiceProvider);

    if (result.isNotEmpty) {
      await analytics.identify(result);
    }

    unawaited(
      analytics.track(
        AnalyticsEvents.signInCompleted,
        properties: {AnalyticsParameters.authProvider: providerName},
      ),
    );

    if (navigator.canPop()) {
      navigator.pop(result);
    }
  }
}
