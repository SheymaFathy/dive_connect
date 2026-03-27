import 'package:dive_connect/core/cache/cache_helper.dart';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/utilies/extensions/app_extensions.dart';
import 'package:dive_connect/features/tourist/home/models/trip_model.dart';
import 'package:dive_connect/features/tourist/home/views/widgets/custom_background.dart';
import 'package:dive_connect/features/tourist/trip_details/veiw_models/cubit/book_trip_cubit.dart';
import 'package:dive_connect/features/tourist/trip_details/views/widgets/book_now.dart';
import 'package:dive_connect/features/tourist/trip_details/views/widgets/reviews_list.dart';
import 'package:dive_connect/features/tourist/trip_details/views/widgets/trip_details.dart';
import 'package:dive_connect/features/tourist/trip_details/views/widgets/trip_reviews.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dive_connect/core/components/custom_elevated_button_with_icon.dart';
import 'package:dive_connect/core/app_route/route_names.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TripDetailsScreenBody extends StatelessWidget {
  const TripDetailsScreenBody({
    super.key,
    required this.tripModel,
  });

  final TripModel tripModel;

  @override
  Widget build(BuildContext context) {
    // helper to check if current tourist has a booking for this trip
    Future<Map<String, dynamic>?> _fetchBookingAndDiver() async {
      try {
        final client = getIt<SupabaseClient>();
        final currentUserId = getIt<CacheHelper>().getUserModel()!.id;
        final bookings = await client
            .from('bookings')
            .select()
            .eq('trip_id', tripModel.id)
            .eq('tourist_id', currentUserId);

        if (bookings == null || (bookings as List).isEmpty) return null;

        final booking = (bookings as List).first as Map<String, dynamic>;
        final diverId = booking['diver_id']?.toString();
        if (diverId == null || diverId.isEmpty) return null;

        // fetch diver user from users table to pass as other_user in ChatModel
        final userResp = await client
            .from('users')
            .select()
            .eq('id', diverId)
            .single();

        return {
          'diverId': diverId,
          'diverUser': userResp,
        };
      } catch (_) {
        return null;
      }
    }

    return CustomBackground(
      child: BlocProvider(
        create: (context) => BookTripCubit(tripId: tripModel.id),
        child: Stack(
          children: [
            CustomScrollView(
              slivers: [
                TripDetails(tripModel: tripModel),
                TripReviews(
                  tripId: tripModel.id,
                ),
                ReviewsList(),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: context.screenHeight * 0.1,
                  ),
                ),
              ],
            ),
            // If current user is diver -> hide booking/chat action
            getIt<CacheHelper>().getUserModel()!.role == "diver"
                ? SizedBox()
                : FutureBuilder<Map<String, dynamic>?>(
                    future: _fetchBookingAndDiver(),
                    builder: (context, snapshot) {
                      // while loading, keep space empty so UI doesn't jump
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return SizedBox();
                      }

                      final bookingData = snapshot.data;

                      // if no booking -> show BookNow button
                      if (bookingData == null) {
                        return BookNow(
                          tripId: tripModel.id,
                        );
                      }

                      // booking exists -> show Chat button that opens chat with diver
                      final currentUserId = getIt<CacheHelper>().getUserModel()!.id;
                      final diverId = bookingData['diverId'] as String;
                      final diverUser = bookingData['diverUser'] as Map<String, dynamic>?;

                      return Positioned(
                        bottom: context.screenHeight * 0.02,
                        right: context.screenWidth * 0.03,
                        left: context.screenWidth * 0.03,
                        child: CustomElevatedButtonWithIcon(
                          name: 'Chat with diver',
                          backgroundColor: Colors.green.shade700,
                          enableBorder: true,
                          height: context.screenHeight * 0.068,
                          textStyle: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                          width: double.infinity,
                          onPressed: () {
                            final args = {
                              'id': '',
                              'tourist_id': currentUserId,
                              'diver_id': diverId,
                              if (diverUser != null) 'other_user': diverUser,
                              'sender_role': 'tourist',
                            };
                            context.pushNamed(RouteNames.chatScreen, arguments: args);
                          },
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
