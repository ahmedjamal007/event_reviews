// These mirror the Django REST serializers so the app is type-safe.

class User {
  final int id;
  final String username;
  final String fullName;
  final bool isSuperuser;

  User({
    required this.id,
    required this.username,
    required this.fullName,
    required this.isSuperuser,
  });

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: j['id'] as int,
        username: j['username'] as String,
        fullName: (j['full_name'] ?? '') as String,
        isSuperuser: (j['is_superuser'] ?? false) as bool,
      );
}

class Hall {
  final int id;
  final String nameAr;
  final int floor;
  final int capacity;
  final bool isActive;

  Hall({
    required this.id,
    required this.nameAr,
    required this.floor,
    required this.capacity,
    required this.isActive,
  });

  factory Hall.fromJson(Map<String, dynamic> j) => Hall(
        id: j['id'] as int,
        nameAr: j['name_ar'] as String,
        floor: (j['floor'] ?? 0) as int,
        capacity: (j['capacity'] ?? 0) as int,
        isActive: (j['is_active'] ?? true) as bool,
      );
}

class EventItem {
  final int id;
  final String name;
  final String eventType;
  final String eventTypeLabel;
  final int hall;
  final String hallName;
  final int hallCapacity;
  final String eventDate; // YYYY-MM-DD
  final bool reviewsOpen;
  final int ticketsCount;
  final String createdAt;

  EventItem({
    required this.id,
    required this.name,
    required this.eventType,
    required this.eventTypeLabel,
    required this.hall,
    required this.hallName,
    required this.hallCapacity,
    required this.eventDate,
    required this.reviewsOpen,
    required this.ticketsCount,
    required this.createdAt,
  });

  factory EventItem.fromJson(Map<String, dynamic> j) => EventItem(
        id: j['id'] as int,
        name: j['name'] as String,
        eventType: (j['event_type'] ?? '') as String,
        eventTypeLabel: (j['event_type_label'] ?? '') as String,
        hall: (j['hall'] ?? 0) as int,
        hallName: (j['hall_name'] ?? '') as String,
        hallCapacity: (j['hall_capacity'] ?? 0) as int,
        eventDate: (j['event_date'] ?? '') as String,
        reviewsOpen: (j['reviews_open'] ?? false) as bool,
        ticketsCount: (j['tickets_count'] ?? 0) as int,
        createdAt: (j['created_at'] ?? '') as String,
      );
}

class Ticket {
  final int id;
  final int event;
  final String eventName;
  final String ticketNumber;
  final String holderName;
  final bool isReviewed;
  final String createdAt;

  Ticket({
    required this.id,
    required this.event,
    required this.eventName,
    required this.ticketNumber,
    required this.holderName,
    required this.isReviewed,
    required this.createdAt,
  });

  factory Ticket.fromJson(Map<String, dynamic> j) => Ticket(
        id: j['id'] as int,
        event: (j['event'] ?? 0) as int,
        eventName: (j['event_name'] ?? '') as String,
        ticketNumber: (j['ticket_number'] ?? '') as String,
        holderName: (j['holder_name'] ?? '') as String,
        isReviewed: (j['is_reviewed'] ?? false) as bool,
        createdAt: (j['created_at'] ?? '') as String,
      );
}

class PerEventStat {
  final int id;
  final String name;
  final String eventType;
  final String? hallName;
  final int? hallCapacity;
  final String eventDate;
  final bool reviewsOpen;
  final int ticketsCount;
  final int reviewsCount;
  final double responseRate;
  final double? averageRating;

  PerEventStat({
    required this.id,
    required this.name,
    required this.eventType,
    required this.hallName,
    required this.hallCapacity,
    required this.eventDate,
    required this.reviewsOpen,
    required this.ticketsCount,
    required this.reviewsCount,
    required this.responseRate,
    required this.averageRating,
  });

  factory PerEventStat.fromJson(Map<String, dynamic> j) => PerEventStat(
        id: j['id'] as int,
        name: j['name'] as String,
        eventType: (j['event_type'] ?? '') as String,
        hallName: j['hall_name'] as String?,
        hallCapacity: j['hall_capacity'] as int?,
        eventDate: (j['event_date'] ?? '') as String,
        reviewsOpen: (j['reviews_open'] ?? false) as bool,
        ticketsCount: (j['tickets_count'] ?? 0) as int,
        reviewsCount: (j['reviews_count'] ?? 0) as int,
        responseRate: ((j['response_rate'] ?? 0) as num).toDouble(),
        averageRating: (j['average_rating'] as num?)?.toDouble(),
      );
}

class Totals {
  final int events;
  final int tickets;
  final int reviews;
  Totals({required this.events, required this.tickets, required this.reviews});

  factory Totals.fromJson(Map<String, dynamic> j) => Totals(
        events: (j['events'] ?? 0) as int,
        tickets: (j['tickets'] ?? 0) as int,
        reviews: (j['reviews'] ?? 0) as int,
      );
}

class Summary {
  final Totals totals;
  final double? overallAverageRating;
  final double responseRate;
  final double? recommendRate;
  final Map<String, int> starDistribution;
  final List<PerEventStat> events;

  Summary({
    required this.totals,
    required this.overallAverageRating,
    required this.responseRate,
    required this.recommendRate,
    required this.starDistribution,
    required this.events,
  });

  factory Summary.fromJson(Map<String, dynamic> j) => Summary(
        totals: Totals.fromJson(j['totals'] as Map<String, dynamic>),
        overallAverageRating: (j['overall_average_rating'] as num?)?.toDouble(),
        responseRate: ((j['response_rate'] ?? 0) as num).toDouble(),
        recommendRate: (j['recommend_rate'] as num?)?.toDouble(),
        starDistribution: ((j['star_distribution'] ?? {}) as Map<String, dynamic>)
            .map((k, v) => MapEntry(k, (v as num).toInt())),
        events: ((j['events'] ?? []) as List)
            .map((e) => PerEventStat.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
}
