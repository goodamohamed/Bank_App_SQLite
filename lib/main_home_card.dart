import 'package:flutter/material.dart';

class MainHomeCard extends StatelessWidget {
  const MainHomeCard({
    super.key,
    required this.title,
    required this.subTitle,
    required this.icon,
    required this.circleAvatarColor,
    this.onTap
  });

  final String title;
  final String subTitle;

  final IconData icon;
  final Color circleAvatarColor;

  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
      child: ListTile(
        visualDensity: const VisualDensity(vertical: 3, horizontal: 1),
        onTap: onTap,
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: circleAvatarColor,
          child: Icon(icon, color: Color(0xFF1A1C29)),
        ),
        tileColor: Color.fromARGB(255, 51, 54, 73).withValues(alpha: 0.5),
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Colors.white, width: 1.5),
          borderRadius: BorderRadius.circular(12),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(subTitle, style: TextStyle(color: Color(0xFF9BA1BD))),
      ),
    );
  }
}
