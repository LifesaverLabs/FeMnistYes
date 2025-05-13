import 'package:flutter/material.dart';

class ConsentHomeScreenButton extends StatelessWidget {
  final String buttonActionText;
  final String buttonDescriptionText;
  final String url;
  final Color buttonColor;
  final Color textColor;
  final double? width;
  final Function onPressed;
  final String? badgeText;

  const ConsentHomeScreenButton({
    super.key,
    required this.buttonActionText,
    required this.buttonDescriptionText,
    required this.url,
    required this.buttonColor,
    required this.textColor,
    required this.onPressed,
    this.width,
    this.badgeText,
  });

  @override
  Widget build(BuildContext t) {
    return FilledButton(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        backgroundColor: buttonColor,
      ),
      onPressed: () {
        this.onPressed();
        debugPrint(
          "Clicked the $buttonActionText button, described as $buttonDescriptionText",
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            height: 90,
            width: width ?? 400,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  buttonActionText,
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold, color: textColor),
                ),
                SizedBox(height: 5),
                Text(
                  buttonDescriptionText,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: textColor),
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
                  boxShadow: [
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
}
