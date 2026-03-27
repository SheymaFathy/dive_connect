import 'package:dive_connect/core/utilies/colors/app_colors.dart';
import 'package:dive_connect/core/utilies/sizes/sized_config.dart';
import 'package:dive_connect/features/diver/add_trip/views/widgets/trip_text_form_field.dart';
import 'package:flutter/material.dart';

class LocationSection extends StatelessWidget {
  const LocationSection({
    super.key,
    required this.tripLocationController,
  });

  final TextEditingController tripLocationController;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: SizeConfig.width * 0.02),
      child: Card(
        elevation: 6,
        color: AppColors.thirdColor.withOpacity(0.8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Padding(
          padding: EdgeInsets.all(SizeConfig.width * 0.04),
          child: Column(
            children: [
              TripTextFormField(
                controller: tripLocationController,
                label: 'Trip Location',
                icon: Icons.location_on,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter trip location';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
