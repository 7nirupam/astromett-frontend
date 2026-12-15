enum ConsultationMode { text, voice, video }

class AstrologerReview {
  const AstrologerReview({
    required this.author,
    required this.rating,
    required this.comment,
    required this.dateLabel,
  });

  final String author;
  final double rating;
  final String comment;
  final String dateLabel;
}

class AstrologerProfile {
  const AstrologerProfile({
    required this.id,
    required this.name,
    required this.specialty,
    required this.languages,
    required this.experienceYears,
    required this.rating,
    required this.consultationsCount,
    required this.feePerSession,
    required this.isAvailableNow,
    required this.bio,
    this.reviews = const [],
  });

  final String id;
  final String name;
  final String specialty;
  final List<String> languages;
  final int experienceYears;
  final double rating;
  final int consultationsCount;
  final int feePerSession;
  final bool isAvailableNow;
  final String bio;
  final List<AstrologerReview> reviews;

  String get initials {
    final parts = name.split(' ');
    if (parts.length < 2) return name[0];
    return '${parts.first[0]}${parts.last[0]}';
  }
}

class ConsultationBooking {
  const ConsultationBooking({
    required this.id,
    required this.astrologerId,
    required this.astrologerName,
    required this.slotLabel,
    required this.topic,
    required this.mode,
    required this.paymentMethod,
    required this.feePaid,
    required this.status,
  });

  final String id;
  final String astrologerId;
  final String astrologerName;
  final String slotLabel;
  final String topic;
  final ConsultationMode mode;
  final String paymentMethod;
  final int feePaid;
  final String status;
}

class ConsultationMessage {
  const ConsultationMessage({
    required this.id,
    required this.astrologerId,
    required this.isUser,
    required this.text,
    required this.sentAt,
  });

  final String id;
  final String astrologerId;
  final bool isUser;
  final String text;
  final DateTime sentAt;
}
