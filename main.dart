import 'package:flutter/material.dart';

void main() {
  runApp(const AgeApp());
}

class AgeApp extends StatelessWidget {
  const AgeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Age Calculator',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.transparent,
      ),
      home: const AgeHomePage(),
    );
  }
}

class AgeHomePage extends StatefulWidget {
  const AgeHomePage({super.key});

  @override
  State<AgeHomePage> createState() => _AgeHomePageState();
}

class _AgeHomePageState extends State<AgeHomePage> {
  DateTime? selectedDate;
  AgeResult? ageResult;
  int? nextBirthdayDays;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1900, 1, 1),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF7B2FF7),
              secondary: Color(0xFFFF8C42),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        ageResult = null;
        nextBirthdayDays = null;
      });
    }
  }

  void _calculateAge() {
    if (selectedDate == null) return;

    final today = DateTime.now();
    int years = today.year - selectedDate!.year;
    int months = today.month - selectedDate!.month;
    int days = today.day - selectedDate!.day;

    if (days < 0) {
      months--;
      final prevMonthLastDay = DateTime(today.year, today.month, 0).day;
      days += prevMonthLastDay;
    }

    if (months < 0) {
      years--;
      months += 12;
    }

    DateTime nextBirthday =
        DateTime(today.year, selectedDate!.month, selectedDate!.day);

    if (nextBirthday.isBefore(DateTime(today.year, today.month, today.day)) ||
        nextBirthday.isAtSameMomentAs(
          DateTime(today.year, today.month, today.day).subtract(
            const Duration(seconds: 1),
          ),
        )) {
      nextBirthday =
          DateTime(today.year + 1, selectedDate!.month, selectedDate!.day);
    }

    final difference = nextBirthday.difference(
      DateTime(today.year, today.month, today.day),
    );

    setState(() {
      ageResult = AgeResult(years: years, months: months, days: days);
      nextBirthdayDays = difference.inDays;
    });
  }

  String _formatDate(DateTime date) {
    return "${date.day.toString().padLeft(2, '0')}/"
        "${date.month.toString().padLeft(2, '0')}/"
        "${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF654EA3),
              Color(0xFFEAafc8),
              Color(0xFF43C6AC),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const SizedBox(height: 10),
                const CircleAvatar(
                  radius: 36,
                  backgroundColor: Colors.white,
                  child: Icon(
                    Icons.cake_rounded,
                    size: 38,
                    color: Colors.pink,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  "Age Calculator",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Beautifully calculate your exact age",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.white70,
                  ),
                ),
                const SizedBox(height: 24),

                _GlassCard(
                  child: Column(
                    children: [
                      _InfoTile(
                        icon: Icons.today_rounded,
                        title: "Today's Date",
                        value: _formatDate(today),
                      ),
                      const SizedBox(height: 16),
                      _InfoTile(
                        icon: Icons.calendar_month_rounded,
                        title: "Selected Birth Date",
                        value: selectedDate == null
                            ? "No date selected"
                            : _formatDate(selectedDate!),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.date_range_rounded),
                    label: const Text("Pick Date of Birth"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF7B2FF7),
                      foregroundColor: Colors.white,
                      elevation: 10,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 14),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: selectedDate == null ? null : _calculateAge,
                    icon: const Icon(Icons.auto_awesome_rounded),
                    label: const Text("Calculate Now"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF8C42),
                      foregroundColor: Colors.white,
                      elevation: 10,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: FadeTransition(
                        opacity: animation,
                        child: child,
                      ),
                    );
                  },
                  child: ageResult == null
                      ? const SizedBox.shrink()
                      : Column(
                          key: ValueKey(ageResult.hashCode),
                          children: [
                            _ResultCard(
                              ageResult: ageResult!,
                              nextBirthdayDays: nextBirthdayDays!,
                            ),
                            const SizedBox(height: 16),
                            _BirthdayCountdownCard(
                              daysLeft: nextBirthdayDays!,
                            ),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AgeResult {
  final int years;
  final int months;
  final int days;

  AgeResult({
    required this.years,
    required this.months,
    required this.days,
  });
}

class _GlassCard extends StatelessWidget {
  final Widget child;

  const _GlassCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.16),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withOpacity(0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: Colors.white.withOpacity(0.22),
          child: Icon(icon, color: Colors.white),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ResultCard extends StatelessWidget {
  final AgeResult ageResult;
  final int nextBirthdayDays;

  const _ResultCard({
    required this.ageResult,
    required this.nextBirthdayDays,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFFFF758C),
            Color(0xFFFFB199),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: Colors.pink.withOpacity(0.28),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            "Your Exact Age",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _AgeBox(value: "${ageResult.years}", label: "Years"),
              _AgeBox(value: "${ageResult.months}", label: "Months"),
              _AgeBox(value: "${ageResult.days}", label: "Days"),
            ],
          ),
        ],
      ),
    );
  }
}

class _BirthdayCountdownCard extends StatelessWidget {
  final int daysLeft;

  const _BirthdayCountdownCard({
    required this.daysLeft,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF36D1DC),
            Color(0xFF5B86E5),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.blue.withOpacity(0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            "Next Birthday",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            daysLeft == 0
                ? "🎉 Happy Birthday!"
                : "$daysLeft days left",
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _AgeBox extends StatelessWidget {
  final String value;
  final String label;

  const _AgeBox({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black54,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
