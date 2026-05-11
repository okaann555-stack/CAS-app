// lib/screens/dashboard/admin_dashboard.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // For SystemChrome

// Admin Pages
import '../../admin/add_assignments_page.dart';
import '../../admin/add_courses_page.dart';
import '../../admin/add_events_page.dart';
import '../../admin/add_notes_page.dart';
import '../../admin/add_timetable_page.dart';
import '../../admin/mark_attendance_page.dart';
import '../../admin/add_results_page.dart';
import '../../admin/challenge_page.dart';
import '../../admin/projects_page.dart';
import '../../admin/subjects_page.dart';
import '../../admin/report_page.dart';

// Auth
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../login_screen.dart';
import '../pages/notifications_page.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> with SingleTickerProviderStateMixin {
  String userName = "ADMIN USER";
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
        userName = user.displayName?.toUpperCase()?? "ADMIN USER";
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

  final List<Map<String, dynamic>> tools = [
    {"title": "Courses", "icon": Icons.book_outlined, "page": const AddCoursesPage()},
    {"title": "Assignments", "icon": Icons.assignment_outlined, "page": const AddAssignmentsPage()},
    {"title": "Notes", "icon": Icons.note_outlined, "page": const AddNotesPage()},
    {"title": "Events", "icon": Icons.event_outlined, "page": const AddEventsPage()},
    {"title": "Results", "icon": Icons.grade_outlined, "page": const AddResultsPage()},
    {"title": "Timetable", "icon": Icons.schedule_outlined, "page": const AddTimetablePage()},
    {"title": "Attendance", "icon": Icons.check_circle_outlined, "page": const MarkAttendancePage()},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4F8), // Light background color from image
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
      ),
      body: FadeTransition( // Overall fade-in for the whole dashboard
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
                          "Welcome",
                          style: TextStyle(
                            color: Colors.black87,
                            fontSize: 30, // Slightly larger
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          userName,
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            fontSize: 18, // Slightly larger
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        // The 'F' icon with a subtle glow
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [Colors.blue.shade700, Colors.blue.shade400],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.blue.withOpacity(0.4),
                                blurRadius: 10,
                                spreadRadius: 1,
                              ),
                            ],
                          ),
                          child: const Text(
                            "F",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        // User Avatar with gradient border
                        Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [Colors.purple.shade400, Colors.blue.shade400],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(color: Colors.transparent, width: 2), // Placeholder for gradient border
                          ),
                          child: CircleAvatar(
                            backgroundColor: Colors.white, // Avatar background
                            radius: 20,
                            child: Text(
                              userName.isNotEmpty? userName[0].toUpperCase() : "A",
                              style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold),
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
                      hintText: "Search anything...",
                      hintStyle: TextStyle(color: Colors.grey.shade500),
                      prefixIcon: Icon(Icons.search, color: Colors.grey.shade500),
                      border: InputBorder.none,
                      suffixIcon: Icon(Icons.mic, color: Colors.grey.shade500), // Added mic icon
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                /// "FREED" CARD (Banner with subtle background animation/pattern)
                // This will be a custom widget to encapsulate the animation logic
                _FreedBannerCard(),

                const SizedBox(height: 25),

                /// HORIZONTAL NAVIGATION (News, Report, Challenge, Subjects, Project)
                SizedBox(
                  height: 100, // Adjusted height for more padding
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _AnimatedNavIcon(icon: Icons.article_outlined, title: "News", onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationsPage()));
                      }, iconColor: Colors.orange.shade400),
                      _AnimatedNavIcon(
  icon: Icons.report_outlined,
  title: "Report",
  onTap: () {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ReportPage()));
  },
  iconColor: Colors.blue.shade400,
),
                      _AnimatedNavIcon(
  icon: Icons.report_outlined,
  title: "Challenge",
  onTap: () {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ChallengePage()));
  },
  iconColor: const Color.fromARGB(255, 240, 39, 4),
),
                      _AnimatedNavIcon(
  icon: Icons.report_outlined,
  title: "Subjects",
  onTap: () {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const SubjectsPage()));
  },
  iconColor: const Color.from(alpha: 1, red: 1, green: 0, blue: 0.984),
),
                      _AnimatedNavIcon(
  icon: Icons.report_outlined,
  title: "Project",
  onTap: () {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const ProjectsPage()));
  },
  iconColor: Colors.blue.shade400,
),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                /// YOUR ORIGINAL ANALYTICS CARDS - STYLED FOR NEXT LEVEL
                const Text(
                  "Analytics Overview",
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 15),
                Row(
                  children: [
                    _AnalyticsCardPro("Students", "1200", Icons.people_outline, Colors.blue),
                    const SizedBox(width: 10),
                    _AnalyticsCardPro("Courses", "40", Icons.book_outlined, Colors.green),
                    const SizedBox(width: 10),
                    _AnalyticsCardPro("Attendance", "93%", Icons.check_circle_outline, Colors.orange),
                  ],
                ),

                const SizedBox(height: 30),

                /// YOUR ORIGINAL ADMIN TOOLS - GRID WITH INTERACTIVE CARDS
                const Text(
                  "Admin Tools",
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
                    childAspectRatio: 1.1, // Slightly adjusted for effect
                  ),
                  itemCount: tools.length,
                  itemBuilder: (context, index) {
                    final item = tools[index];
                    return _InteractiveGridCard(
                      title: item["title"],
                      icon: item["icon"],
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => item["page"]));
                      },
                      // Assign colors for variety, or cycle through a list
                      cardColor: [
                        Colors.purple.shade500, Colors.blue.shade500, Colors.red.shade500,
                        Colors.green.shade500, Colors.orange.shade500, Colors.teal.shade500,
                        Colors.pink.shade500
                      ][index % 7], // Example: cycling colors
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
}

// --- CUSTOM WIDGETS FOR "NEXT LEVEL" UI ---

// 1. Animated Navigation Icon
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
              padding: const EdgeInsets.all(16), // Increased padding
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20), // More rounded corners
                boxShadow: [
                  BoxShadow(
                    color: widget.iconColor.withOpacity(0.3), // Stronger, colored shadow
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                    spreadRadius: 2,
                  ),
                ],
                border: Border.all(color: widget.iconColor.withOpacity(0.1), width: 1), // Subtle border
              ),
              child: Icon(widget.icon, color: widget.iconColor, size: 32), // Larger icon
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

// 2. Analytics Card with more dynamic styling
class _AnalyticsCardPro extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;

  const _AnalyticsCardPro(this.title, this.value, this.icon, this.accentColor);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20), // More padding
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25), // More rounded
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(.2), // Colored, diffused shadow
              blurRadius: 15,
              offset: const Offset(0, 8),
              spreadRadius: 2,
            )
          ],
          border: Border.all(color: accentColor.withOpacity(0.1), width: 1), // Subtle border
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: accentColor, size: 30), // Larger icon with accent color
            const SizedBox(height: 15),
            Text(
              value,
              style: TextStyle(
                color: Colors.black87,
                fontSize: 26, // Larger value
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: TextStyle(
                color: Colors.grey.shade700,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// 3. Interactive Grid Card for Admin Tools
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
            gradient: LinearGradient( // Subtle gradient background
              colors: [widget.cardColor.withOpacity(0.9), widget.cardColor.withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(25), // More rounded corners
            boxShadow: [
              BoxShadow(
                color: widget.cardColor.withOpacity(.3), // Colored, stronger shadow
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
                size: 48, // Larger icon
                color: Colors.white.withOpacity(0.9), // Slightly translucent white
              ),
              const SizedBox(height: 12),
              Text(
                widget.title,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.95),
                  fontSize: 18, // Larger text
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

// 4. Freed Banner Card with a subtle background animation
class _FreedBannerCard extends StatefulWidget {
  @override
  __FreedBannerCardState createState() => __FreedBannerCardState();
}

class __FreedBannerCardState extends State<_FreedBannerCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10), // Longer duration for subtle movement
      reverseDuration: const Duration(seconds: 10),
    );

    _animation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutCubic),
    );

    _controller.repeat(reverse: true); // Loop animation back and forth
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 160, // Slightly taller
      width: double.infinity,
      padding: const EdgeInsets.all(25), // More padding
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.deepPurple.shade700,
            Colors.blue.shade800,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(25), // More rounded
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withOpacity(0.3), // Deeper shadow
            blurRadius: 25,
            offset: const Offset(0, 15),
            spreadRadius: 3,
          ),
        ],
      ),
      child: Stack(
        children: [
          // Subtle background animation (moving shapes)
          AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return Positioned(
                left: -50 + _animation.value * 100, // Move from left to right
                top: 20 + _animation.value * -40, // Move up and down
                child: Transform.rotate(
                  angle: _animation.value * 2 * 3.14159, // Rotate
                  child: Icon(
                    Icons.school,
                    color: Colors.white.withOpacity(0.08), // Very subtle
                    size: 150,
                  ),
                ),
              );
            },
          ),
          Positioned(
            right: -50 + _animation.value * -100, // Opposite movement
            bottom: 30 + _animation.value * 40,
            child: Transform.rotate(
              angle: _animation.value * -2 * 3.14159,
              child: Icon(
                Icons.lightbulb,
                color: Colors.white.withOpacity(0.08),
                size: 120,
              ),
            ),
          ),

          // Foreground content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "FREED",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 32, // Larger
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5, // Spacing for flair
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "For The Best Schools\nwith the brightest minds", // Changed text slightly
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9), // More opaque
                  fontSize: 17, // Larger
                  height: 1.3,
                ),
              ),
              const Spacer(),
              ElevatedButton(
                onPressed: () {
                  // Handle EXAM DATE button tap
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange.shade600,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12), // More rounded
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10), // Larger button
                  elevation: 8, // More elevation for button
                  shadowColor: Colors.orange.withOpacity(0.4),
                ),
                child: const Text(
                  "EXAM DATE",
                  style: TextStyle(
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