import 'package:dive_connect/core/cache/cache_helper.dart';
import 'package:dive_connect/core/components/custom_icon_button.dart';
import 'package:dive_connect/core/di/dependancy_injection.dart';
import 'package:dive_connect/core/utilies/extensions/app_extensions.dart';
import 'package:dive_connect/core/utilies/styles/app_text_styles.dart';
import 'package:dive_connect/generated/locale_keys.g.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class HomeScreenHeader extends StatelessWidget {
  const HomeScreenHeader({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final user = getIt<CacheHelper>().getUserModel();
    if (user == null) {
      return const SizedBox.shrink();
    }

    final firstName = user.name.trim().isEmpty
        ? ''
        : user.name.trim().split(RegExp(r'\s+')).first;
    final imageUrl = user.image.trim();
    final avatarSize = context.screenWidth * 0.13;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        ClipOval(
          child: imageUrl.isEmpty
              ? Container(
                  width: avatarSize,
                  height: avatarSize,
                  color: Colors.white24,
                  alignment: Alignment.center,
                  child: Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: context.screenWidth * 0.08,
                  ),
                )
              : Image.network(
                  imageUrl,
                  width: avatarSize,
                  height: avatarSize,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: avatarSize,
                    height: avatarSize,
                    color: Colors.white24,
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.person_rounded,
                      color: Colors.white,
                      size: context.screenWidth * 0.08,
                    ),
                  ),
                ),
        ),
        SizedBox(width: context.screenWidth * 0.03),
        Expanded(
          child: Text(
            firstName.isEmpty
                ? LocaleKeys.hi.tr()
                : '${LocaleKeys.hi.tr()} $firstName!',
            style: AppTextStyles.title24WhiteW900,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        CustomIconButton(
          icon: Icons.filter_list_sharp,
          iconColor: Colors.white,
          onPressed: () {},
          size: context.screenWidth * 0.08,
        ),
      ],
    );
  }
}
