import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:google_fonts/google_fonts.dart'; // Ensure this is in pubspec.yaml

// You'll need these packages in your pubspec.yaml:
// url_launcher: ^latest_version
// google_fonts: ^latest_version

class AssignmentsPage extends StatefulWidget {
  const AssignmentsPage({super.key});

  @override
  State<AssignmentsPage> createState() => _AssignmentsPageState();
}

class _AssignmentsPageState extends State<AssignmentsPage> with TickerProviderStateMixin {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Animation controllers for subtle effects
  late AnimationController _headerAnimationController;
  late Animation<double> _headerOpacity;
  late Animation<Offset> _headerOffset;

  @override
  void initState() {
    super.initState();
    _headerAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _headerOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _headerAnimationController, curve: Curves.easeOut),
    );
    _headerOffset = Tween<Offset>(begin: const Offset(0.0, -0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _headerAnimationController, curve: Curves.easeOut),
    );

    _headerAnimationController.forward();
  }

  @override
  void dispose() {
    _headerAnimationController.dispose();
    super.dispose();
  }

  // --- Function to launch a URL (for downloading files) ---
  Future<void> _launchUrl(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open file: $url')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.indigo.shade50, // A more refined light background
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80.0), // Slightly taller AppBar
        child: SlideTransition(
          position: _headerOffset,
          child: FadeTransition(
            opacity: _headerOpacity,
            child: AppBar(
              title: Text(
                "Your Assignments",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w800, // Extra bold
                  color: Colors.white,
                  fontSize: 22,
                ),
              ),
              centerTitle: false,
              backgroundColor: Colors.transparent, // Transparent to show gradient below
              elevation: 0,
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.deepPurple, Colors.indigo.shade700], // Deeper, richer gradient
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(25)), // Rounded bottom edge
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      spreadRadius: 0,
                      blurRadius: 10,
                      offset: const Offset(0, 5), // Adds a soft shadow
                    ),
                  ],
                ),
                padding: const EdgeInsets.only(bottom: 10), // Padding inside the rounded container
                alignment: Alignment.bottomLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 20.0),
                  child: Text(
                    "Stay on track with your tasks.", // A small sub-headline
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.white70,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 28), // Rounded icon
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Notifications coming soon!')),
                    );
                  },
                ),
                const SizedBox(width: 10),
              ],
            ),
          ),
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _firestore.collection('assignments').orderBy('dueDate', descending: false).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline_rounded, size: 60, color: Colors.redAccent),
                  const SizedBox(height: 20),
                  Text(
                    'Error loading assignments!',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(fontSize: 18, color: Colors.redAccent, fontWeight: FontWeight.w600),
                  ),
                  Text(
                    'Please try again later. ${snapshot.error.toString().split(':')[0]}',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.deepPurple));
          }

          final assignments = snapshot.data!.docs;

          if (assignments.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32.0), // More padding
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.task_alt_rounded, // A more positive empty state icon
                      size: 90,
                      color: Colors.indigo.shade200,
                    ),
                    const SizedBox(height: 25),
                    Text(
                      "All clear! No assignments due.",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        color: Colors.indigo.shade700,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Enjoy your free time, or check for new tasks soon!",
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: assignments.length,
            itemBuilder: (context, index) {
              final assignmentData = assignments[index].data() as Map<String, dynamic>;
              DateTime dueDate = (assignmentData['dueDate'] as Timestamp).toDate();
              String formattedDueDate =
                  '${dueDate.day}/${dueDate.month}/${dueDate.year} at ${dueDate.hour}:${dueDate.minute.toString().padLeft(2, '0')}';
              bool isOverdue = dueDate.isBefore(DateTime.now());

              return AssignmentCard(
                assignmentData: assignmentData,
                formattedDueDate: formattedDueDate,
                isOverdue: isOverdue,
                onLaunchUrl: _launchUrl,
                index: index, // Pass index for staggered animation
              );
            },
          );
        },
      ),
    );
  }
}

// Separate Widget for the Assignment Card for better organization and animation control
class AssignmentCard extends StatefulWidget {
  final Map<String, dynamic> assignmentData;
  final String formattedDueDate;
  final bool isOverdue;
  final Future<void> Function(String) onLaunchUrl;
  final int index;

  const AssignmentCard({
    super.key,
    required this.assignmentData,
    required this.formattedDueDate,
    required this.isOverdue,
    required this.onLaunchUrl,
    required this.index,
  });

  @override
  State<AssignmentCard> createState() => _AssignmentCardState();
}

class _AssignmentCardState extends State<AssignmentCard> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 300 + widget.index * 50), // Staggered animation
    );
    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _slideAnimation = Tween<Offset>(begin: const Offset(0.0, 0.2), end: Offset.zero).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _opacityAnimation,
        child: Card(
          margin: const EdgeInsets.only(bottom: 16.0),
          elevation: 8, // Even higher elevation for depth
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20), // More rounded corners
          ),
          clipBehavior: Clip.antiAlias, // Ensures internal content respects border radius
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            leading: _buildLeadingIcon(),
            title: Text(
              widget.assignmentData['title']?? 'No Title',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: Colors.indigo.shade800, // Deeper title color
              ),
            ),
            subtitle: _buildSubtitle(),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(25, 0, 25, 25),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(color: Colors.indigo.shade100, height: 30, thickness: 1.5), // Thicker divider
                    Text(
                      widget.assignmentData['description']?? 'No description provided.',
                      style: GoogleFonts.poppins(fontSize: 15, color: Colors.grey[800], height: 1.6), // Better line height
                    ),
                    const SizedBox(height: 20),
                    if (widget.assignmentData['fileUrl']!= null && widget.assignmentData['fileUrl'].isNotEmpty)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => widget.onLaunchUrl(widget.assignmentData['fileUrl']),
                          icon: const Icon(Icons.cloud_download_rounded, size: 22), // Different download icon
                          label: Text(
                            'Download Assignment',
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 16),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.teal.shade500, // A vibrant action color
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14), // More vertical padding
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 5, // More button shadow
                            shadowColor: Colors.teal.shade300,
                          ),
                        ),
                      ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Uploaded: ${(widget.assignmentData['uploadedAt'] as Timestamp).toDate().toLocal().toString().split(' ')[0]}',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500], fontStyle: FontStyle.italic),
                        ),
                        Text(
                          'By: ${widget.assignmentData['uploadedBy']?? 'Admin'}',
                          style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[500], fontStyle: FontStyle.italic),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLeadingIcon() {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: widget.isOverdue? Colors.red.shade400 : Colors.indigo.shade600,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: widget.isOverdue? Colors.red.shade200 : Colors.indigo.shade300,
            blurRadius: 8,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Icon(
        widget.isOverdue? Icons.timer_off_rounded : Icons.assignment_turned_in_rounded, // More thematic icons
        color: Colors.white,
        size: 26,
      ),
    );
  }

  Widget _buildSubtitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 4),
        Text(
          widget.assignmentData['course']?? 'N/A',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey[700],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 2),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: widget.isOverdue? Colors.red.shade100 : Colors.green.shade50,
            borderRadius: BorderRadius.circular(5),
          ),
          child: Text(
            'Due: ${widget.formattedDueDate}',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: widget.isOverdue? Colors.red.shade700 : Colors.green.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}