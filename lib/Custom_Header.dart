import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final Widget? leading;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final bool showActionIcon;
  final VoidCallback? onMenuActionTap;

  const CustomAppBar({
    Key? key,
    this.title = '',
    this.leading,
    this.titleWidget,
    this.actions,
    this.showActionIcon = false,
    this.onMenuActionTap,
  }) : super(key: key);

  @override
  Size get preferredSize => const Size(double.maxFinite, 80);

  @override
  Widget build(BuildContext context) {
    return SafeArea(

      child: Padding(

        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 25 / 2.5),
        child: Stack(
          children: [
            Positioned.fill(
              child: titleWidget == null
                  ? Center(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.black,
                  ),
                ),
              )
                  : Center(child: titleWidget!),
            ),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                leading ?? const BackButton(color: Colors.black),

                if (actions != null && actions!.isNotEmpty)
                  Row(children: actions!)
                else if (showActionIcon)
                  InkWell(
                    onTap: onMenuActionTap,
                    child: const Padding(
                      padding: EdgeInsets.all(10.0),
                      child: Icon(Iconsax.shopping_cart, color: Colors.black),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
