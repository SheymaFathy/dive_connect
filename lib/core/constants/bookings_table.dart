/// أسماء أعمدة جدول `bookings` كما في قاعدة البيانات (Supabase).
/// tourist_id, diver_name, trip_id, scheduled_date, status → NOT NULL
abstract final class BookingsTable {
  static const touristId = 'tourist_id';
  static const diverId = 'diver_id';
  static const diverName = 'diver_name';
  static const tripId = 'trip_id';
  static const scheduledDate = 'scheduled_date';
  static const status = 'status';
  static const notes = 'notes';
}

/// قيم `status` المستخدمة في التطبيق (يتوافق مع الفلاتر في طلبات السائح/الغواص).
abstract final class BookingStatusValue {
  /// حجز جديد بانتظار رد الغواص
  static const waitingForDiver = 'waiting_for_diver';
  static const pending = 'pending';
  static const active = 'active';
  static const completed = 'completed';
  static const rejected = 'rejected';
}
