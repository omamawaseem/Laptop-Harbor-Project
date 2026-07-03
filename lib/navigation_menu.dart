import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'data/HomePage.dart';
import 'data/ShopPage.dart';
import 'data/WishList.dart';
import 'data/Profile.dart';

class NavigationMenu extends StatefulWidget {
  const NavigationMenu({super.key});

  @override
  State<NavigationMenu> createState() => _NavigationMenuState();
}

class _NavigationMenuState extends State<NavigationMenu> {
  final Color brown = const Color(0xFF603813);
  final Color black = const Color(0xFF000000);

  int _currentIndex = 0;

  final List<Widget> _pages = const [
    Homepage(),
    ShopPage(),
    Wishlist(),
    ProfilePage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: brown,
        unselectedItemColor: black,
        currentIndex: _currentIndex,
        showUnselectedLabels: true,
        onTap: (int newIndex) {
          setState(() {
            _currentIndex = newIndex;
          });
        },
        items: const [
          BottomNavigationBarItem(
            label: "Home",
            icon: Icon(Iconsax.home),
          ),
          BottomNavigationBarItem(
            label: "Shop",
            icon: Icon(Iconsax.shop),
          ),
          BottomNavigationBarItem(
            label: "Wishlist",
            icon: Icon(Iconsax.heart),
          ),
          BottomNavigationBarItem(
            label: "Profile",
            icon: Icon(Icons.person),
          ),
        ],
      ),
    );
  }
}
