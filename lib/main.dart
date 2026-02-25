import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

void main() => runApp(const MyApp());

/* =========================================================
  APP
========================================================= */
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Student Dashboard",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: null,
      ),
      home: const StudentDashboard(),
    );
  }
}

/* =========================================================
  MODELS
========================================================= */
enum SchoolType { high, secondary, primary, nursery }

class SchoolCardData {
  final SchoolType type;
  final String title;
  final String subtitle;
  final int students;
  final int classrooms;
  final List<Color> gradient;
  final String emoji;

  const SchoolCardData({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.students,
    required this.classrooms,
    required this.gradient,
    required this.emoji,
  });
}

enum ExamStatus { pass, fail, retest, inProgress }

class ExamItem {
  final ExamStatus status;
  int count; // editable for demo
  int percent; // editable for demo

  ExamItem({required this.status, required this.count, required this.percent});
}

/* =========================================================
  DASHBOARD (STATEFUL - lots of functions)
========================================================= */
class StudentDashboard extends StatefulWidget {
  const StudentDashboard({super.key});

  @override
  State<StudentDashboard> createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  // Top stats (editable)
  int totalStudents = 373;
  int facultyMembers = 34;
  int busTransportation = 206;

  // Quick stats (demo)
  int studentAttendance = 234;
  int studentRetention = 78; // %
  int facultyAttendance = 29;
  int facultyRetention = 96; // %

  // Exam items (interactive sliders)
  final List<ExamItem> examItems = [
    ExamItem(status: ExamStatus.pass, count: 98, percent: 36),
    ExamItem(status: ExamStatus.fail, count: 42, percent: 16),
    ExamItem(status: ExamStatus.retest, count: 54, percent: 20),
    ExamItem(status: ExamStatus.inProgress, count: 76, percent: 28),
  ];

  // Event tabs
  int selectedEventTab = 0;

  // Search & filter
  final TextEditingController searchCtrl = TextEditingController();
  SchoolType? filterType; // null = all

  // Chart data (editable)
  final List<int> learningHoursByMonth = [120, 124, 132, 108, 126, 123, 121, 130, 134, 118, 136, 120];
  int lessons = 176;
  int during = 206;

  // Enrollment line (2017..2024)
  final List<double> enrollment = [2.0, 2.8, 2.2, 3.4, 3.0, 3.8, 4.2, 4.0];

  // Gender counts
  int female = 205;
  int male = 168;

  // Course ring
  int courses = 35;
  int completedPct = 60;
  int progressPct = 30;
  int toStartPct = 10;

  // School cards mock
  final List<SchoolCardData> schools = const [
    SchoolCardData(
      type: SchoolType.high,
      title: "High School",
      subtitle: "Have four hundred grades, from ninth to twelfth.\nIn high schools, students begin a longer stint\nin such school around age eleven.",
      students: 382,
      classrooms: 13,
      gradient: [Color(0xFFEE5A5A), Color(0xFFB152F3)],
      emoji: "🎓",
    ),
    SchoolCardData(
      type: SchoolType.secondary,
      title: "Secondary School",
      subtitle: "Grades are 6th, 7th, 8th, 9th and 9th, although\nsome schools districts include 9th grade in\ntheir middle school programs.",
      students: 373,
      classrooms: 12,
      gradient: [Color(0xFFFF7A59), Color(0xFF7B6BFF)],
      emoji: "🏫",
    ),
    SchoolCardData(
      type: SchoolType.primary,
      title: "Primary School",
      subtitle: "Encompasses grades 1-8 and students learn basic\nskills in areas such as reading, writing and math.",
      students: 359,
      classrooms: 12,
      gradient: [Color(0xFF7B6BFF), Color(0xFF4ED0E8)],
      emoji: "📘",
    ),
    SchoolCardData(
      type: SchoolType.nursery,
      title: "Nursery School",
      subtitle: "Ages between three and five years, staffed by\nsuitably qualified and other professionals who\nencourage and supervise educational.",
      students: 486,
      classrooms: 16,
      gradient: [Color(0xFF3DDC97), Color(0xFF4A78FF)],
      emoji: "🧸",
    ),
  ];

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  /* =========================================================
    FUNCTIONS (actions)
  ========================================================= */
  void _incrementStudents() => setState(() => totalStudents++);
  void _decrementStudents() => setState(() => totalStudents = max(0, totalStudents - 1));

  void _randomizeData() {
    final rnd = Random();
    setState(() {
      studentAttendance = 180 + rnd.nextInt(100);
      studentRetention = 60 + rnd.nextInt(40);
      facultyAttendance = 10 + rnd.nextInt(30);
      facultyRetention = 70 + rnd.nextInt(30);

      for (final it in examItems) {
        it.count = 20 + rnd.nextInt(120);
        it.percent = 10 + rnd.nextInt(60);
      }

      for (int i = 0; i < learningHoursByMonth.length; i++) {
        learningHoursByMonth[i] = 105 + rnd.nextInt(40);
      }

      lessons = 120 + rnd.nextInt(120);
      during = 150 + rnd.nextInt(120);

      female = 150 + rnd.nextInt(120);
      male = 120 + rnd.nextInt(120);

      enrollment.setAll(0, List.generate(8, (i) => 2.0 + rnd.nextDouble() * 2.5));

      courses = 20 + rnd.nextInt(40);
      completedPct = 40 + rnd.nextInt(50);
      progressPct = 10 + rnd.nextInt(40);
      toStartPct = max(0, 100 - completedPct - progressPct);
    });
  }

  List<SchoolCardData> get _filteredSchools {
    final q = searchCtrl.text.trim().toLowerCase();
    return schools.where((s) {
      final matchType = filterType == null || s.type == filterType;
      final matchText = q.isEmpty || s.title.toLowerCase().contains(q) || s.subtitle.toLowerCase().contains(q);
      return matchType && matchText;
    }).toList();
  }

  /* =========================================================
    UI
  ========================================================= */
  @override
  Widget build(BuildContext context) {
    final bg = const Color(0xFFF3F6FB);

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            final isWide = c.maxWidth >= 1100; // desktop/web
            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1200),
                  child: Column(
                    children: [
                      _topBanner(),
                      const SizedBox(height: 12),
                      _topSummaryRow(),
                      const SizedBox(height: 12),

                      if (isWide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 4, child: _leftColumn()),
                            const SizedBox(width: 12),
                            Expanded(flex: 6, child: _rightColumn()),
                          ],
                        )
                      else ...[
                        _leftColumn(),
                        const SizedBox(height: 12),
                        _rightColumn(),
                      ],

                      const SizedBox(height: 18),
                      _footerActions(),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /* =========================================================
    TOP BANNER (dark header like image)
  ========================================================= */
  Widget _topBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0B0C2A), Color(0xFF07072A), Color(0xFF1A0B45)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // left logo + title
          Expanded(
            flex: 5,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                _LogoRow(),
                SizedBox(height: 10),
                Text(
                  "Student Management Dashboard",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.2,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  "A dashboard is a visualization of the gist of important bits of information used generally for an overview\n"
                      "a particular situation. A set of dashboard displays vital, accurate and factual information in a graphical or\n"
                      "pictorial form which is easy to process in a single glance. Using a colour coding method which can either be\n"
                      "user-defined or by default it highlights information.",
                  style: TextStyle(color: Color(0xFFD6D8FF), height: 1.2),
                ),
              ],
            ),
          ),

          const SizedBox(width: 10),

          // Right side: schools list cards (like image)
          Expanded(
            flex: 5,
            child: _schoolsPanel(),
          ),
        ],
      ),
    );
  }

  static Widget _schoolsPanel() {
    return const _SchoolsPanelStatic();
  }

  /* =========================================================
    TOP SUMMARY ROW (students + faculty + bus)
  ========================================================= */
  Widget _topSummaryRow() {
    return Row(
      children: [
        Expanded(
          child: _pillStats(
            leftNumber: "$totalStudents",
            leftLabel: "Total\nStudents",
            rightNumber: "$facultyMembers",
            rightLabel: "Faculty\nMembers",
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _busCard(),
        ),
      ],
    );
  }

  Widget _pillStats({
    required String leftNumber,
    required String leftLabel,
    required String rightNumber,
    required String rightLabel,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 16, color: Color(0x14000000), offset: Offset(0, 8))],
      ),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                Text(leftNumber, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF1D2A7A))),
                const SizedBox(width: 10),
                Text(leftLabel, style: const TextStyle(color: Color(0xFF6570B5), height: 1.1)),
              ],
            ),
          ),
          Container(width: 1, height: 36, color: const Color(0xFFE9ECF7)),
          Expanded(
            child: Row(
              children: [
                const SizedBox(width: 14),
                Text(rightNumber, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Color(0xFF1D2A7A))),
                const SizedBox(width: 10),
                Text(rightLabel, style: const TextStyle(color: Color(0xFF6570B5), height: 1.1)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _busCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 16, color: Color(0x14000000), offset: Offset(0, 8))],
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFF2F4FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Center(child: Text("🚌", style: TextStyle(fontSize: 26))),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Transportation", style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1A235E))),
                const SizedBox(height: 4),
                Text(
                  "$busTransportation Students\nBus Transportation",
                  style: const TextStyle(color: Color(0xFF6570B5), height: 1.2),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            children: [
              _miniIconButton(icon: Icons.remove, onTap: () => setState(() => busTransportation = max(0, busTransportation - 1))),
              const SizedBox(height: 8),
              _miniIconButton(icon: Icons.add, onTap: () => setState(() => busTransportation++)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniIconButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FF),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: const Color(0xFF1D2A7A)),
      ),
    );
  }

  /* =========================================================
    LEFT / RIGHT COLUMNS
  ========================================================= */
  Widget _leftColumn() {
    return Column(
      children: [
        _quickStatsGrid(),
        const SizedBox(height: 12),
        _examResultsCard(),
      ],
    );
  }

  Widget _rightColumn() {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _eventsCard()),
            const SizedBox(width: 12),
            Expanded(child: _learningHoursCard()),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _coursesRingCard()),
            const SizedBox(width: 12),
            Expanded(child: _enrollmentLineCard()),
          ],
        ),
      ],
    );
  }

  /* =========================================================
    QUICK STATS GRID
  ========================================================= */
  Widget _quickStatsGrid() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 16, color: Color(0x14000000), offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Other Level's", style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1A235E))),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _miniStatBox("Student\nAttendance", "$studentAttendance", const Color(0xFFEAF2FF)),
              _miniStatBox("Student\nRetention Rate", "$studentRetention%", const Color(0xFFFFEEF1)),
              _miniStatBox("Faculty\nAttendance", "$facultyAttendance", const Color(0xFFFFF7E8)),
              _miniStatBox("Faculty\nRetention Rate", "$facultyRetention%", const Color(0xFFE9FFF3)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _miniStatBox(String title, String value, Color bg) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Color(0xFF1A235E), fontWeight: FontWeight.w700, height: 1.1)),
          const SizedBox(height: 10),
          Text(value, style: const TextStyle(color: Color(0xFF1A235E), fontSize: 20, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }

  /* =========================================================
    EXAM RESULTS OVERVIEW (with interactive sliders)
  ========================================================= */
  Widget _examResultsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 16, color: Color(0x14000000), offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Examination Results Overview", style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF1A235E))),
          const SizedBox(height: 12),
          ...examItems.map((e) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _examRow(e),
          )),
        ],
      ),
    );
  }

  Widget _examRow(ExamItem item) {
    final cfg = _examConfig(item.status);
    final title = cfg.$1;
    final color = cfg.$2;
    final sub = cfg.$3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 16)),
            const Spacer(),
            Text("${item.count}", style: TextStyle(color: color, fontWeight: FontWeight.w900)),
            const SizedBox(width: 14),
            Text("${item.percent}%", style: TextStyle(color: color, fontWeight: FontWeight.w900)),
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  trackHeight: 8,
                  thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
                  overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
                ),
                child: Slider(
                  value: item.percent.toDouble(),
                  min: 0,
                  max: 100,
                  activeColor: color,
                  inactiveColor: const Color(0xFFEAEFFF),
                  onChanged: (v) {
                    setState(() {
                      item.percent = v.round();
                      // small realistic coupling for demo:
                      item.count = max(0, (totalStudents * item.percent / 100).round());
                    });
                  },
                ),
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(sub, style: TextStyle(color: color, fontWeight: FontWeight.w800)),
        ),
      ],
    );
  }

  // returns (title, color, subtitle)
  (String, Color, String) _examConfig(ExamStatus s) {
    switch (s) {
      case ExamStatus.pass:
        return ("Pass", const Color(0xFF2CCB8C), "Ready to move to Next Grade");
      case ExamStatus.fail:
        return ("Fail", const Color(0xFFFF5B5B), "Restart the Grade");
      case ExamStatus.retest:
        return ("Retest", const Color(0xFFFFB020), "Restart the Exam");
      case ExamStatus.inProgress:
        return ("In Progress", const Color(0xFF7B3EF2), "Students are now examining");
    }
  }

  /* =========================================================
    EVENTS CARD (tabs + main banner)
  ========================================================= */
  Widget _eventsCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 16, color: Color(0x14000000), offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // image banner
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: 150,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F70FF), Color(0xFF68D1FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Stack(
                children: const [
                  Positioned(left: 14, top: 12, child: Text("🎓", style: TextStyle(fontSize: 32))),
                  Positioned(
                    left: 14,
                    bottom: 14,
                    right: 14,
                    child: Text(
                      "Golden vocal harmony\nTuesday, March 30, 2021",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16, height: 1.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text("Main Events", style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1A235E))),
          const SizedBox(height: 8),
          Row(
            children: List.generate(3, (i) => _eventTab(i)),
          ),
        ],
      ),
    );
  }

  Widget _eventTab(int index) {
    final active = selectedEventTab == index;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => setState(() => selectedEventTab = index),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: active ? const Color(0xFF1D2A7A) : const Color(0xFFF1F4FF),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              "${index + 1}",
              style: TextStyle(
                color: active ? Colors.white : const Color(0xFF1D2A7A),
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /* =========================================================
    LEARNING HOURS (bar chart)
  ========================================================= */
  Widget _learningHoursCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 16, color: Color(0x14000000), offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text("Learning Hours Overview", style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1A235E))),
              ),
              _chipCount("$lessons", "Lessons"),
              const SizedBox(width: 8),
              _chipCount("$during", "During"),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(height: 170, child: _barChart()),
        ],
      ),
    );
  }

  Widget _chipCount(String val, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(val, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1A235E))),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Color(0xFF6570B5), fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }

  Widget _barChart() {
    final months = const ["Jan", "Feb", "Mar", "Apr", "May", "Aug", "Sep", "Oct", "Nov", "Dec"];
    // mapping indices (like image has gaps), but keep 12 bars for simplicity
    return BarChart(
      BarChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 34,
              getTitlesWidget: (v, meta) {
                if (v % 10 != 0) return const SizedBox.shrink();
                return Text("${v.toInt()}", style: const TextStyle(color: Color(0xFF9AA4D6), fontSize: 11));
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, meta) {
                final i = v.toInt();
                if (i < 0 || i >= 12) return const SizedBox.shrink();
                final label = (i == 5) ? "Aug" : (i == 6) ? "Sep" : (i == 7) ? "Oct" : (i == 8) ? "Nov" : (i == 9) ? "Dec" : months[min(i, months.length - 1)];
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(label, style: const TextStyle(color: Color(0xFF9AA4D6), fontSize: 11)),
                );
              },
              reservedSize: 28,
            ),
          ),
        ),
        barGroups: List.generate(12, (i) {
          final y = learningHoursByMonth[i].toDouble();
          final isHighlight = i == 9; // like image one purple-ish highlight
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: y,
                width: 14,
                borderRadius: BorderRadius.circular(6),
                color: isHighlight ? const Color(0xFF6B2EF2) : const Color(0xFF8FB1E8),
              ),
            ],
          );
        }),
      ),
    );
  }

  /* =========================================================
    COURSES RING (progress)
  ========================================================= */
  Widget _coursesRingCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF4FFF7),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 16, color: Color(0x14000000), offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(" ", style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1A235E))),
          Center(
            child: SizedBox(
              width: 150,
              height: 150,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 0,
                      centerSpaceRadius: 46,
                      startDegreeOffset: -90,
                      sections: [
                        PieChartSectionData(
                          value: completedPct.toDouble(),
                          color: const Color(0xFF2CCB8C),
                          radius: 22,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: progressPct.toDouble(),
                          color: const Color(0xFF9FE6C5),
                          radius: 22,
                          showTitle: false,
                        ),
                        PieChartSectionData(
                          value: toStartPct.toDouble(),
                          color: const Color(0xFFDFF7EA),
                          radius: 22,
                          showTitle: false,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text("$courses", style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFF1A235E))),
                      const Text("Courses", style: TextStyle(color: Color(0xFF6570B5), fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _legendDot(const Color(0xFF2CCB8C), "$completedPct%\nCompleted"),
              _legendDot(const Color(0xFF9FE6C5), "$progressPct%\nProgress"),
              _legendDot(const Color(0xFFDFF7EA), "$toStartPct%\nTo Start"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _legendDot(Color c, String txt) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Text(txt, style: const TextStyle(color: Color(0xFF1A235E), fontWeight: FontWeight.w800, height: 1.1)),
      ],
    );
  }

  /* =========================================================
    ENROLLMENT LINE (line chart)
  ========================================================= */
  Widget _enrollmentLineCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 16, color: Color(0x14000000), offset: Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Students Enrollment Details", style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF1A235E))),
          const SizedBox(height: 6),
          Row(
            children: [
              const Text("Enrollment by Gender", style: TextStyle(color: Color(0xFF9AA4D6), fontWeight: FontWeight.w700)),
              const Spacer(),
              _genderDot(const Color(0xFFFF5B5B), "F $female"),
              const SizedBox(width: 10),
              _genderDot(const Color(0xFF4A78FF), "M $male"),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(height: 170, child: _lineChart()),
        ],
      ),
    );
  }

  Widget _genderDot(Color c, String txt) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(txt, style: const TextStyle(color: Color(0xFF1A235E), fontWeight: FontWeight.w900)),
      ],
    );
  }

  Widget _lineChart() {
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              getTitlesWidget: (v, meta) {
                final year = 2017 + v.toInt();
                if (year < 2017 || year > 2024) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text("$year", style: const TextStyle(color: Color(0xFF9AA4D6), fontSize: 11)),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          handleBuiltInTouches: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (spots) => spots
                .map((s) => LineTooltipItem(
              "Year ${2017 + s.x.toInt()} : ${s.y.toStringAsFixed(1)}",
              const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
            ))
                .toList(),
          ),
        ),
        minX: 0,
        maxX: 7,
        minY: 0,
        maxY: 6,
        lineBarsData: [
          LineChartBarData(
            isCurved: true,
            curveSmoothness: 0.22,
            barWidth: 5,
            color: const Color(0xFF7B3EF2),
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(show: true, color: const Color(0x337B3EF2)),
            spots: List.generate(enrollment.length, (i) => FlSpot(i.toDouble(), enrollment[i])),
          ),
          // dashed trend line like image (light red)
          LineChartBarData(
            isCurved: true,
            barWidth: 2,
            color: const Color(0x66FF5B5B),
            dotData: const FlDotData(show: false),
            dashArray: [8, 6],
            spots: [
              const FlSpot(0, 1.5),
              const FlSpot(3, 2.2),
              const FlSpot(7, 5.2),
            ],
          ),
        ],
      ),
    );
  }

  /* =========================================================
    FOOTER ACTIONS (extra functions)
  ========================================================= */
  Widget _footerActions() {
    return Row(
      children: [
        Expanded(
          child: _actionButton(
            icon: Icons.shuffle,
            label: "Randomize (demo)",
            onTap: _randomizeData,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionButton(
            icon: Icons.add_circle_outline,
            label: "Add Student",
            onTap: _incrementStudents,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _actionButton(
            icon: Icons.remove_circle_outline,
            label: "Remove Student",
            onTap: _decrementStudents,
          ),
        ),
      ],
    );
  }

  Widget _actionButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1D2A7A),
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(blurRadius: 18, color: Color(0x22000000), offset: Offset(0, 10))],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 10),
            Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}

/* =========================================================
  STATIC COMPONENTS used in top banner (so it matches image)
========================================================= */

class _LogoRow extends StatelessWidget {
  const _LogoRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.school_rounded, color: Colors.white),
        ),
        const SizedBox(width: 10),
        const Text(
          "Student",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ],
    );
  }
}

class _SchoolsPanelStatic extends StatefulWidget {
  const _SchoolsPanelStatic();

  @override
  State<_SchoolsPanelStatic> createState() => _SchoolsPanelStaticState();
}

class _SchoolsPanelStaticState extends State<_SchoolsPanelStatic> {
  final TextEditingController _search = TextEditingController();
  SchoolType? _filter;

  final List<SchoolCardData> _schools = const [
    SchoolCardData(
      type: SchoolType.high,
      title: "High School",
      subtitle: "Have four hundred grades, from ninth to twelfth\nin high schools, students begin a longer stint\nin such school around age eleven.",
      students: 382,
      classrooms: 13,
      gradient: [Color(0xFFEE5A5A), Color(0xFFB152F3)],
      emoji: "🎓",
    ),
    SchoolCardData(
      type: SchoolType.secondary,
      title: "Secondary School",
      subtitle: "Grades are 6th, 7th, 8th, 9th, and 9th, although\nsome school districts include 9th grade in\ntheir middle school programs.",
      students: 373,
      classrooms: 12,
      gradient: [Color(0xFFFF7A59), Color(0xFF7B6BFF)],
      emoji: "🏫",
    ),
    SchoolCardData(
      type: SchoolType.primary,
      title: "Primary School",
      subtitle: "Encompasses grades 1-8 and students learn basic\nskills in areas such as reading, writing and math.",
      students: 359,
      classrooms: 12,
      gradient: [Color(0xFF7B6BFF), Color(0xFF4ED0E8)],
      emoji: "📘",
    ),
    SchoolCardData(
      type: SchoolType.nursery,
      title: "Nursery School",
      subtitle: "Ages between three and five years, staffed by\nsuitably qualified and other professionals who\nencourage and supervise educational.",
      students: 486,
      classrooms: 16,
      gradient: [Color(0xFF3DDC97), Color(0xFF4A78FF)],
      emoji: "🧸",
    ),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<SchoolCardData> get filtered {
    final q = _search.text.trim().toLowerCase();
    return _schools.where((s) {
      final matchType = _filter == null || s.type == _filter;
      final matchText = q.isEmpty || s.title.toLowerCase().contains(q) || s.subtitle.toLowerCase().contains(q);
      return matchType && matchText;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // search + filter row (function)
        Row(
          children: [
            Expanded(
              child: Container(
                height: 42,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.12)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.search, color: Colors.white70, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _search,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                        decoration: const InputDecoration(
                          hintText: "Search school...",
                          hintStyle: TextStyle(color: Color(0xBBD6D8FF)),
                          border: InputBorder.none,
                        ),
                        onChanged: (_) => setState(() {}),
                      ),
                    ),
                    if (_search.text.isNotEmpty)
                      InkWell(
                        onTap: () {
                          _search.clear();
                          setState(() {});
                        },
                        child: const Icon(Icons.close, color: Colors.white70, size: 18),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            _filterBtn(),
          ],
        ),
        const SizedBox(height: 10),

        // list
        ...filtered.map((s) => Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _schoolCard(s),
        )),
      ],
    );
  }

  Widget _filterBtn() {
    return PopupMenuButton<SchoolType?>(
      initialValue: _filter,
      tooltip: "Filter",
      onSelected: (v) => setState(() => _filter = v),
      itemBuilder: (context) => [
        const PopupMenuItem(value: null, child: Text("All")),
        const PopupMenuItem(value: SchoolType.high, child: Text("High School")),
        const PopupMenuItem(value: SchoolType.secondary, child: Text("Secondary School")),
        const PopupMenuItem(value: SchoolType.primary, child: Text("Primary School")),
        const PopupMenuItem(value: SchoolType.nursery, child: Text("Nursery School")),
      ],
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.10),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withOpacity(0.12)),
        ),
        child: const Row(
          children: [
            Icon(Icons.tune_rounded, color: Colors.white70, size: 18),
            SizedBox(width: 6),
            Text("Filter", style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }

  Widget _schoolCard(SchoolCardData s) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: s.gradient, begin: Alignment.centerLeft, end: Alignment.centerRight),
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(blurRadius: 18, color: Color(0x22000000), offset: Offset(0, 10))],
      ),
      child: Row(
        children: [
          Text(s.emoji, style: const TextStyle(fontSize: 34)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
                const SizedBox(height: 4),
                Text(s.subtitle, style: const TextStyle(color: Color(0xFFF2F2FF), height: 1.1, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text("${s.students}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
              const Text("Students", style: TextStyle(color: Color(0xFFF2F2FF), fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text("${s.classrooms}", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18)),
              const Text("Classrooms", style: TextStyle(color: Color(0xFFF2F2FF), fontWeight: FontWeight.w700)),
            ],
          ),
        ],
      ),
    );
  }
}
