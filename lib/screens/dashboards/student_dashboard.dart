// lib/screens/dashboard/student_dashboard.dart

import 'package:college_app/screens/pages/results_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Assuming these are your student-specific pages
import '../pages/assignments_page.dart';
import '../pages/attendance_page.dart';
import '../pages/courses_page.dart';
import '../pages/events_page.dart';
import '../pages/timetable_page.dart';
import '../pages/notes_page.dart';

// Auth
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../login_screen.dart';

// Import the 'next-level' custom widgets (or re-implement them here if you prefer)
// For simplicity, I'll copy the widgets here, but in a real app, you might put them
// in a shared `widgets` folder.

// --------------------------------------------------------------------------------
// --- START: Reused/Adapted Custom Widgets from Admin Dashboard (for consistency)
// --------------------------------------------------------------------------------

// Animated Navigation Icon
class _AnimatedNavIcon extends StatefulWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color iconColor;

  const _AnimatedNavIcon({
    required this.icon,
    required this.title,
    required this.onTap,
    required this.iconColor,
  });

  @override
  _AnimatedNavIconState createState() => _AnimatedNavIconState();
}

class _AnimatedNavIconState extends State<_AnimatedNavIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.9).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: widget.iconColor.withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                    spreadRadius: 2,
                  ),
                ],
                border: Border.all(color: widget.iconColor.withOpacity(0.1), width: 1),
              ),
              child: Icon(widget.icon, color: widget.iconColor, size: 32),
            ),
            const SizedBox(height: 10),
            Text(
              widget.title,
              style: TextStyle(
                color: Colors.grey.shade800,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Interactive Grid Card for Student Tools
class _InteractiveGridCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;
  final Color cardColor;

  const _InteractiveGridCard({
    required this.title,
    required this.icon,
    required this.onTap,
    required this.cardColor,
  });

  @override
  _InteractiveGridCardState createState() => _InteractiveGridCardState();
}

class _InteractiveGridCardState extends State<_InteractiveGridCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.forward();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.reverse();
    widget.onTap();
  }

  void _onTapCancel() {
    _controller.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: _onTapDown,
      onTapUp: _onTapUp,
      onTapCancel: _onTapCancel,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [widget.cardColor.withOpacity(0.9), widget.cardColor.withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: widget.cardColor.withOpacity(.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
                spreadRadius: 2,
              )
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                widget.icon,
                size: 48,
                color: Colors.white.withOpacity(0.9),
              ),
              const SizedBox(height: 12),
              Text(
                widget.title,
                textAlign: TextAlign.center, // Center text for better fit
                style: TextStyle(
                  color: Colors.white.withOpacity(0.95),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}

// Freed Banner Card with a subtle background animation (re-adapted for student side)
class _StudentBannerCard extends StatefulWidget {
  final String title;
  final String description;
  final String buttonText;
  final IconData icon; // New icon for the banner
  final Color primaryColor;
  final Color secondaryColor;

  const _StudentBannerCard({
    required this.title,
    required this.description,
    required this.buttonText,
    required this.icon,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  __StudentBannerCardState createState() => __StudentBannerCardState();
}

class __StudentBannerCardState extends State<_StudentBannerCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
      reverseDuration: const Duration(seconds: 10),
    );

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160,
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            widget.primaryColor,
            widget.secondaryColor,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: widget.primaryColor.withOpacity(0.3),
            blurRadius: 25,
            offset: const Offset(0, 15),
            spreadRadius: 3,
          ),
        ],
      ),
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Positioned(
                left: -50 + _animation.value * 100,
                top: 20 + _animation.value * -40,
                child: Transform.rotate(
                  angle: _animation.value * 2 * 3.14159,
                  child: Icon(
                    widget.icon,
                    color: Colors.white.withOpacity(0.08),
                    size: 150,
                  ),
                ),
              );
            },
          ),
          Positioned(
            right: -50 + _animation.value * -100,
            bottom: 30 + _animation.value * 40,
            child: Transform.rotate(
              angle: _animation.value * -2 * 3.14159,
              child: Icon(
                Icons.star, // Another generic star icon
                color: Colors.white.withOpacity(0.08),
                size: 120,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.description,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 17,
                  height: 1.3,
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  // Handle button tap
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade600,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
                  elevation: 8,
                  shadowColor: Colors.orange.withOpacity(0.4),
                ),
                child: Text(
                  widget.buttonText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
// --------------------------------------------------------------------------------
// --- END: Reused/Adapted Custom Widgets
// --------------------------------------------------------------------------------

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> with SingleTickerProviderStateMixin {
  String userName = "STUDENT NAME"; // Placeholder for student's name
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _loadUserInfo();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
    _animationController.forward();

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark.copyWith(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadUserInfo() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user!= null) {
      setState(() {
        userName = user.displayName?.toUpperCase()?? "STUDENT NAME";
      });
    }
  }

  Future<void> logout() async {
    await FirebaseAuth.instance.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // Student specific tools/sections
  final List<Map<String, dynamic>> studentTools = [
    {"title": "My Courses", "icon": Icons.school_outlined, "page": const StudentCoursesPage()},
    {"title": "Assignments", "icon": Icons.assignment_turned_in_outlined, "page": const AssignmentsPage()},
    {"title": "My Notes", "icon": Icons.notes_outlined, "page": const StudentNotesPage()},
    {"title": "Events Calendar", "icon": Icons.event_note_outlined, "page": const StudentEventsPage()},
    {"title": "Results & Grades", "icon": Icons.bar_chart_outlined, "page": const StudentResultsPage()},
    {"title": "My Timetable", "icon": Icons.schedule_outlined, "page": const StudentTimetablePage()},
    {"title": "Attendance", "icon": Icons.check_circle_outline, "page": const StudentAttendancePage()},
    {"title": "My Courses", "icon": Icons.school_outlined, "page": const StudentCoursesPage()},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8),
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: FadeTransition(
        opacity: _animation,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// HEADER
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Hello there,", // More personal greeting
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          userName.split(' ').first, // Just first name for a friendly touch
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 18,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // Student Avatar with gradient border
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Colors.teal.shade400, Colors.lightBlue.shade400], // Student-themed gradient
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(color: Colors.transparent, width: 2),
                          ),
                          child: CircleAvatar(
                            backgroundColor: Colors.white,
                            radius: 20,
                            child: Text(
                              userName.isNotEmpty? userName[0].toUpperCase() : "S",
                              style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout, color: Colors.grey),
                          onPressed: logout,
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                /// SEARCH BAR
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: "Search your courses, notes...",
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
                      border: InputBorder.none,
                      suffixIcon: Icon(Icons.mic, color: Colors.grey.shade500),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                /// STUDENT WELCOME BANNER (adapted from FREED card)
                const _StudentBannerCard(
                  title: "Your Learning Path",
                  description: "Stay updated with your progress, assignments, and exciting new courses!",
                  buttonText: "VIEW PROGRESS",
                  icon: Icons.lightbulb_outline, // Student-related icon
                  primaryColor: Colors.blueAccent, // Student-themed colors
                  secondaryColor: Colors.purpleAccent,
                ),

                const SizedBox(height: 25),

                /// HORIZONTAL NAVIGATION (Quick Access for Students)
                SizedBox(
                  height: 100,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _AnimatedNavIcon(icon: Icons.calendar_today_outlined, title: "Today", onTap: () {
                        // Navigate to today's schedule/tasks
                      }, iconColor: Colors.red.shade400),
                      _AnimatedNavIcon(icon: Icons.task_alt_outlined, title: "Tasks", onTap: () {
                        // Navigate to assignments/tasks
                      }, iconColor: Colors.blue.shade400),
                      _AnimatedNavIcon(icon: Icons.message_outlined, title: "Chat", onTap: () {
                        // Navigate to chat/messages
                      }, iconColor: Colors.green.shade400),
                      _AnimatedNavIcon(icon: Icons.leaderboard_outlined, title: "Rank", onTap: () {
                        // Navigate to leaderboards/ranking
                      }, iconColor: Colors.orange.shade400),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                /// UPCOMING SECTION (replacing Analytics Overview for students)
                const Text(
                  "Upcoming Deadlines", // Student-specific section
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                // Using a ListView or Column for upcoming items
                Column(
                  children: [
                    _buildUpcomingCard("Math Assignment", "Due: Tomorrow", "10:00 AM", Colors.red.shade400),
                    const SizedBox(height: 10),
                    _buildUpcomingCard("Physics Quiz", "Date: Mar 15", "Chapter 3", Colors.blue.shade400),
                    const SizedBox(height: 10),
                    _buildUpcomingCard("Project Submission", "Due: Mar 20", "Phase 1 Report", Colors.green.shade400),
                  ],
                ),

                const SizedBox(height: 30),

                /// STUDENT TOOLS GRID
                const Text(
                  "My Tools",
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 20),

                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.1,
                  ),
                  itemCount: studentTools.length,
                  itemBuilder: (context, index) {
                    final item = studentTools[index];
                    return _InteractiveGridCard(
                      title: item["title"],
                      icon: item["icon"],
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => item["page"]));
                      },
                      cardColor: [
                        Colors.blue.shade500, Colors.green.shade500, Colors.purple.shade500,
                        Colors.orange.shade500, Colors.teal.shade500, Colors.red.shade500,
                        Colors.cyan.shade500, Colors.indigo.shade500
                      ][index % 8],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // New custom widget for upcoming events/deadlines
  Widget _buildUpcomingCard(String title, String subtitle, String timeOrDetail, Color accentColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: accentColor.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.access_time, color: accentColor, size: 28),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Text(
            timeOrDetail,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: accentColor,
            ),
          ),
        ],
      ),
    );
  }
}