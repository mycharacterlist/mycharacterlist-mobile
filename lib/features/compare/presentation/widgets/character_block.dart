import 'package:flutter/material.dart';

class CharacterBlock extends StatelessWidget {
  const CharacterBlock({
    super.key,
    required this.imagePath,
    required this.title,
    this.textBackgroundColor = const Color(0xFF3F372C),
  });

  final String imagePath;
  final String title;
  final Color textBackgroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 75,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 75,
            height: 65,
            decoration: BoxDecoration(
              color: const Color(0xFF404040),
              border: Border.all(
                color: Colors.black,
                width: 1,
              ),
            ),
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
            ),
          ),
          Container(
            width: 75,
            height: 25,
            alignment: Alignment.center,
            color: textBackgroundColor,
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: 'JosefinSans',
                fontSize: 18,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}