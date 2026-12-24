import 'package:flutter/material.dart';

class GeneratedBlock extends StatelessWidget {
  const GeneratedBlock({
    super.key,
    required this.imagePath,
    required this.title,
    required this.subtitle,
    this.width = 150,
    this.imageHeight = 170,
    this.textHeight = 65,
    this.textBackgroundColor = const Color(0xFFAAAAAA),
  });

  final String imagePath;
  final String title;
  final String subtitle;
  final double width;
  final double imageHeight;
  final double textHeight;
  final Color textBackgroundColor;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: width,
            height: imageHeight,
            color: Colors.white,
            child: Image.asset(
              imagePath,
              fit: BoxFit.cover,
            ),
          ),
          Container(
            width: width,
            constraints: BoxConstraints(
              minHeight: textHeight,
            ),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(
              horizontal: 5,
              vertical: 5,
            ),
            color: textBackgroundColor,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ShaderMask(
                  shaderCallback: (bounds) {
                    return const LinearGradient(
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                      colors: [
                        Color(0xFF000000),
                        Color(0xFF9C008F),
                      ],
                    ).createShader(bounds);
                  },
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    softWrap: true,
                    style: const TextStyle(
                      fontFamily: 'JosefinSlab',
                      fontSize: 25,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  softWrap: true,
                  style: const TextStyle(
                    fontFamily: 'JosefinSlab',
                    fontSize: 22,
                    fontStyle: FontStyle.italic,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}