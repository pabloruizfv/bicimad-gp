import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../app/theme.dart';

class HeadToHeadIcon extends StatelessWidget {
  const HeadToHeadIcon({
    this.width = 44,
    this.height = 24,
    this.semanticLabel = 'Cara a cara',
    super.key,
  });

  static const assetPath = 'assets/bases/head_to_head_base.svg';

  final double width;
  final double height;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: SvgPicture.asset(
        assetPath,
        key: const ValueKey('head-to-head-svg'),
        width: width,
        height: height,
        fit: BoxFit.contain,
        semanticsLabel: semanticLabel,
        colorMapper: Theme.of(context).brightness == Brightness.dark
            ? const _DarkHeadToHeadColors()
            : null,
      ),
    );
  }
}

class _DarkHeadToHeadColors extends ColorMapper {
  const _DarkHeadToHeadColors();

  @override
  Color substitute(
    String? id,
    String elementName,
    String attributeName,
    Color color,
  ) => switch (color) {
    const Color(0xFF171A1F) => AppPalette.text,
    const Color(0xFF1757E8) => AppPalette.primary,
    _ => color,
  };
}
