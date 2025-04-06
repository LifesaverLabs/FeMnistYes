import 'package:flutter/material.dart';

class ConsentHomeScreenButton extends StatelessWidget {
  final String buttonActionText;
  final String buttonDescriptionText;
  final String url;
  final Color buttonColor;
  final Color textColor;
  final double? width;
  final Function onPressed;

  const ConsentHomeScreenButton({
    super.key,
    required this.buttonActionText,
    required this.buttonDescriptionText,
    required this.url,
    required this.buttonColor,
    required this.textColor,
    required this.onPressed,
    this.width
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
      child: Container(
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
    );
  }
}
