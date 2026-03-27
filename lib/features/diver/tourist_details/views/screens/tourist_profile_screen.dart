import 'package:dive_connect/features/diver/tourist_details/models/tourist_details_route_args.dart';
import 'package:dive_connect/features/diver/tourist_details/views/widgets/tourist_details_screen_body.dart';
import 'package:dive_connect/features/tourist/settings/views/widgets/settings_screen_app_bar.dart';
import 'package:dive_connect/generated/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class TouristDetailsScreen extends StatelessWidget {
  const TouristDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final raw = ModalRoute.of(context)!.settings.arguments;
    late final String touristId;
    late final bool isOwnProfile;
    if (raw is TouristDetailsRouteArgs) {
      touristId = raw.touristId;
      isOwnProfile = raw.isOwnProfile;
    } else if (raw is String) {
      touristId = raw;
      isOwnProfile = false;
    } else {
      throw ArgumentError(
        'TouristDetailsScreen expects String id or TouristDetailsRouteArgs.',
      );
    }

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isOwnProfile) ...[
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.only(top: 8),
                child: CustomAppBar(
                  title: LocaleKeys.personal_details.tr(),
                ),
              ),
            ),
          ],
          Expanded(
            child: TouristDetailsScreenBody(touristId: touristId),
          ),
        ],
      ),
    );
  }
}
