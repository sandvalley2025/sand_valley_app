import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

class Basiccontainer extends StatelessWidget {
  const Basiccontainer({super.key, required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 35,
      width: double.infinity,
      color: color,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      // long company names shrink to fit instead of wrapping out of the strip
      child: AutoSizeText(
        text,
        style: const TextStyle(
          fontSize: 20,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        maxLines: 1,
        minFontSize: 12,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
