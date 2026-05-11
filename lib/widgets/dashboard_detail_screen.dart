import 'package:flutter/material.dart';

class DashboardDetailScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Widget childPage;

  const DashboardDetailScreen({
    super.key,
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.childPage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0f172a),
      body: CustomScrollView(
        slivers: [

          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            elevation: 0,
            backgroundColor: iconColor,

            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),

              title: Hero(
                tag: "dashboard_title_$title",
                child: Material(
                  color: Colors.transparent,
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      iconColor,
                      iconColor.withOpacity(0.6),
                      const Color(0xff0f172a),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),

                child: Align(
                  alignment: Alignment.topRight,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 70, right: 25),
                    child: Hero(
                      tag: "dashboard_icon_$title",
                      child: Icon(
                        icon,
                        size: 90,
                        color: Colors.white.withOpacity(0.85),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverFillRemaining(
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xff0f172a),
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(30),
                ),
              ),
              child: childPage,
            ),
          )
        ],
      ),
    );
  }
}