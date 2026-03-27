/// Arguments for [TouristDetailsScreen].
/// When [isOwnProfile] is true, the tourist opened "Personal details" from
/// their own profile (read-only view of the same data divers see).
class TouristDetailsRouteArgs {
  const TouristDetailsRouteArgs({
    required this.touristId,
    this.isOwnProfile = false,
  });

  final String touristId;
  final bool isOwnProfile;
}
