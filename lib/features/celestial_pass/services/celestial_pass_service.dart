import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_config.dart';
import '../models/celestial_pass_state.dart';

/// Backend contract for Celestial Pass subscription SKUs & entitlement status.
abstract class CelestialPassService {
  Future<CelestialPassState> fetchEntitlement();
}

class OfflineCelestialPassService implements CelestialPassService {
  const OfflineCelestialPassService();

  @override
  Future<CelestialPassState> fetchEntitlement() async {
    return const CelestialPassState();
  }
}

class RemoteCelestialPassService implements CelestialPassService {
  const RemoteCelestialPassService(this._client);

  final ApiClient _client;

  @override
  Future<CelestialPassState> fetchEntitlement() async {
    final _ = _client;
    return const CelestialPassState();
  }
}

final celestialPassServiceProvider = Provider<CelestialPassService>((ref) {
  if (ApiConfig.useMockData) {
    return const OfflineCelestialPassService();
  }
  return RemoteCelestialPassService(ref.watch(apiClientProvider));
});
