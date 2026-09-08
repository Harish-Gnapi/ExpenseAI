import 'dart:io';
import 'dart:math';
import 'package:supabase_flutter/supabase_flutter.dart';

class RetryDecision {
  const RetryDecision(this.status, this.consumeAttempt);
  final String status;
  final bool consumeAttempt;
}

RetryDecision classifySyncFailure(Object error, int previousAttempts) {
  if (error is SocketException) return const RetryDecision('offline', false);
  if (error is AuthException) return const RetryDecision('auth', false);
  if (error is PostgrestException) {
    if (['28000', 'PGRST301', 'PGRST302', 'PGRST303'].contains(error.code)) {
      return const RetryDecision('auth', false);
    }
    if (error.code == 'P0001') return const RetryDecision('conflict', false);
    if (error.code?.startsWith('22') == true ||
        error.code?.startsWith('23') == true ||
        ['42501', 'PGRST202', 'PGRST204'].contains(error.code)) {
      return const RetryDecision('attention', false);
    }
  }
  return RetryDecision(
    previousAttempts + 1 >= 5 ? 'attention' : 'pending',
    true,
  );
}

Duration syncBackoff(int attempts, {Random? random}) => Duration(
  seconds: min(
    300,
    5 * pow(2, min(attempts, 6)).toInt() + (random ?? Random()).nextInt(5),
  ),
);
