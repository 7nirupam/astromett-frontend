import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../celestial_pass/providers/celestial_pass_provider.dart';
import '../../wallet/providers/wallet_provider.dart';
import '../models/astrologer_models.dart';

class AstrologerState {
  const AstrologerState({
    required this.astrologers,
    this.bookings = const [],
    this.messagesByAstrologer = const {},
    this.selectedSpecialty = 'All',
  });

  final List<AstrologerProfile> astrologers;
  final List<ConsultationBooking> bookings;
  final Map<String, List<ConsultationMessage>> messagesByAstrologer;
  final String selectedSpecialty;

  AstrologerState copyWith({
    List<AstrologerProfile>? astrologers,
    List<ConsultationBooking>? bookings,
    Map<String, List<ConsultationMessage>>? messagesByAstrologer,
    String? selectedSpecialty,
  }) {
    return AstrologerState(
      astrologers: astrologers ?? this.astrologers,
      bookings: bookings ?? this.bookings,
      messagesByAstrologer: messagesByAstrologer ?? this.messagesByAstrologer,
      selectedSpecialty: selectedSpecialty ?? this.selectedSpecialty,
    );
  }
}

/// Starts empty until verified astrologers are fetched from backend API.
class AstrologerNotifier extends Notifier<AstrologerState> {
  @override
  AstrologerState build() {
    return const AstrologerState(astrologers: []);
  }

  void filterSpecialty(String specialty) {
    state = state.copyWith(selectedSpecialty: specialty);
  }

  int effectiveFeeFor(int baseFee) {
    final pass = ref.read(celestialPassProvider);
    if (pass.isActive && pass.isBillingAvailable) {
      return (baseFee * 0.85).round();
    }
    return baseFee;
  }

  bool createBooking({
    required AstrologerProfile astrologer,
    required String slotLabel,
    required String topic,
    required ConsultationMode mode,
    required String paymentMethod,
  }) {
    final effectiveFee = effectiveFeeFor(astrologer.feePerSession);
    if (paymentMethod == 'Astromett Wallet') {
      final paid = ref
          .read(walletProvider.notifier)
          .deduct(
            effectiveFee.toDouble(),
            title: 'Consultation — ${astrologer.name}',
            category: 'Astrologer',
          );
      if (!paid) return false;
    }

    final booking = ConsultationBooking(
      id: 'bk_${DateTime.now().millisecondsSinceEpoch}',
      astrologerId: astrologer.id,
      astrologerName: astrologer.name,
      slotLabel: slotLabel,
      topic: topic,
      mode: mode,
      paymentMethod: paymentMethod,
      feePaid: effectiveFee,
      status: 'Confirmed',
    );
    state = state.copyWith(bookings: [booking, ...state.bookings]);
    return true;
  }

  void sendConsultationMessage(String astrologerId, String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final current = state.messagesByAstrologer[astrologerId] ?? [];
    final msg = ConsultationMessage(
      id: 'c_${DateTime.now().microsecondsSinceEpoch}',
      astrologerId: astrologerId,
      isUser: true,
      text: trimmed,
      sentAt: DateTime.now(),
    );

    final updated = Map<String, List<ConsultationMessage>>.from(
      state.messagesByAstrologer,
    );
    updated[astrologerId] = [...current, msg];
    state = state.copyWith(messagesByAstrologer: updated);
  }
}

final astrologerProvider =
    NotifierProvider<AstrologerNotifier, AstrologerState>(
      AstrologerNotifier.new,
    );
