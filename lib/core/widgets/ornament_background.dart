import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class OrnamentBackground extends StatelessWidget {
  final Widget child;

  const OrnamentBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -40,
          right: -40,
          child: SvgPicture.asset("assets/svgs/ornament_top.svg", width: 436),
        ),

        Positioned(
          bottom: -40,
          left: -40,
          child: SvgPicture.asset(
            "assets/svgs/ornament_bottom.svg",
            width: 220,
          ),
        ),

        child,
      ],
    );
  }
}
