import 'package:flutter/material.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Icon(Icons.location_on, color: Color(0xFF5B2A91)),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Deliver to\nJaipur, Rajasthan',
                  style: TextStyle(fontWeight: FontWeight.w600)),
            ),
            IconButton(onPressed: () {}, icon: const Icon(Icons.shopping_cart_outlined)),
            IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
          ]),
          const SizedBox(height: 20),
          const Text('EatUnity',
              style: TextStyle(
                  fontSize: 36, fontWeight: FontWeight.w800, color: Color(0xFF3B0A63))),
          const Text('Ghar ka Khana,\nSwad & Sehat Together ✨',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          const SearchBar(
            hintText: 'Search for dishes, chefs...',
            leading: Icon(Icons.search),
          ),
        ],
      );
}