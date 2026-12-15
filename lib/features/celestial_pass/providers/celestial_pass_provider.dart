import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/celestial_pass_state.dart';
import '../services/celestial_pass_service.dart';

/// Read-only Celestial Pass entitlement controller until subscription billing
/// endpoints (Wallet-verified pass checkout / App Store / Play Billing) exist.
class CelestialPassNotifier extends Notifier<CelestialPassState> {
  @override
  CelestialPassState build() => const CelestialPassState();

  Future<void> refreshEntitlement() async {
    final next = await ref
        .read(celestialPassServiceProvider)
        .fetchEntitlement();
    if (!ref.mounted) return;
    state = next;
  }
}

final celestialPassProvider =
    NotifierProvider<CelestialPassNotifier, CelestialPassState>(
      CelestialPassNotifier.new,
    );
