/// Arguments for [DiverDetailsScreen].
/// When [isOwnProfile] is true, the diver opened their profile from the
/// profile tab — hide tourist-only actions (e.g. chat with this diver).
class DiverDetailsRouteArgs {
  const DiverDetailsRouteArgs({
    required this.diverJson,
    this.isOwnProfile = false,
  });

  final Map<String, dynamic> diverJson;
  final bool isOwnProfile;
}
