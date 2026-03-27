import 'package:dive_connect/core/components/custom_icon_button.dart';
import 'package:dive_connect/core/components/custom_text_form_field.dart';
import 'package:dive_connect/core/utilies/extensions/app_extensions.dart';
import 'package:flutter/material.dart';

class SendMessage extends StatelessWidget {
  const SendMessage({
    super.key,
    required this.controller,
    required this.onSend,
  });

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: context.screenWidth * 0.02),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.white),
        borderRadius: BorderRadius.circular(24),
      ),
      child: CustomTextFormField(
        fillColor: Colors.black12,
        controller: controller,
        hintText: 'Enter your message',
        suffixIcon: SizedBox(
          height: context.screenHeight * 0.04,
          width: context.screenWidth * 0.1,
          child: CustomIconButton(
            icon: Icons.send,
            iconColor: Colors.white,
            onPressed: onSend,
          ),
        ),
      ),
    );
  }
}
