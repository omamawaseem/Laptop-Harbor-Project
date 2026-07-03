import 'package:flutter/material.dart';

class PrimaryHeaderContainer extends StatelessWidget {
  final Widget child;


  const PrimaryHeaderContainer({super.key, required this.child});
  final Color brown = const Color(0xFF603813);
  final Color darkGray = const Color(0xFF4F4C4D);
  final Color coolGray = const Color(0xFF8E98A8);
  final Color black = const Color(0xFF000000);
  @override
  Widget build(BuildContext context) {

    return Container(
      color: Colors.white, // base color
      child: Stack(
        children: [
          // Blue curved header background
          Container(
            height: 250, // adjust height for header
            decoration:  BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(40),
                bottomRight: Radius.circular(40),
              ),
            ),
          ),

          // Main content placed above
          child,
        ],
      ),
    );
  }
}
