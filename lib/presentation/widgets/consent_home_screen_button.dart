// Copyright © 2025 Healthy Consent, Public Benefit Corp. All rights reserved.

import 'package:flutter/material.dart';

class ConsentHomeScreenButton extends StatelessWidget {

  const ConsentHomeScreenButton({
    required this.buttonActionText, required this.buttonDescriptionText, required this.url, required this.buttonColor, required this.textColor, required this.onPressed, super.key,
    this.width,
    this.badgeText,
  });
  final String buttonActionText;
  final String buttonDescriptionText;
  final String url;
  final Color buttonColor;
  final Color textColor;
  final double? width;
  final Function onPressed;
  final String? badgeText;

  @override
  Widget build(final BuildContext t) => FilledButton(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: buttonColor,
      ),
      onPressed: () {
        onPressed();
        debugPrint(
          'Clicked the $buttonActionText button, described as $buttonDescriptionText',
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          SizedBox(
            height: 90,
            width: width ?? 400,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  buttonActionText,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  buttonDescriptionText,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),
              ],
            ),
          ),
          if (badgeText != null && badgeText!.isNotEmpty)
            Positioned(
              top: 6,
              right: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.deepOrangeAccent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 3,
                      offset: Offset(1, 2),
                    ),
                  ],
                ),
                child: Text(
                  badgeText!,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
}
