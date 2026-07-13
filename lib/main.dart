// ignore_for_file: deprecated_member_use
//
// Requires two fonts registered in pubspec.yaml (same as the reference
// screen this design borrows from):
//   - Playfair Display (Italic) -> family: 'PlayfairDisplay'
//   - IBM Plex Mono              -> family: 'IBMPlexMono'

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:fl_chart/fl_chart.dart';

void main() {
  runApp(const MyApp());
}

// ─────────────────────────────────────────────────────────────────
//  DESIGN SYSTEM  –  "Career Ledger"  (Apothecary Logbook, reskinned)
//
//  Light — "Day Ledger":
//    Paper      #EEE8DC   bg — aged paper
//    Ink        #1C1510   primary text
//    Dust       #8C7B68   muted / secondary
//    Rule       #C9BFA8   dividers, hairline borders
//    Terracotta #B85C38   accent — success / logged
//
//  Dark — "Night Ledger":
//    Paper      #15100B   bg — ink-black
//    Ink        #EEE8DC   primary text (inverted)
//    Dust       #A6957F   muted / secondary
//    Rule       #3A2F22   dividers
//    Terracotta #C9714A   accent — brightened for contrast
//
//  Fonts:
//    Display – Playfair Display Italic (headers, hero numbers, names)
//    Mono    – IBM Plex Mono           (labels, timestamps, tags, nav)
// ─────────────────────────────────────────────────────────────────

@immutable
class LedgerColors extends ThemeExtension<LedgerColors> {
  final Color paper;
  final Color ink;
  final Color dust;
  final Color rule;
  final Color accent;
  final Color amber;
  final Color rust;
  final Color ghost;

  const LedgerColors({
    required this.paper,
    required this.ink,
    required this.dust,
    required this.rule,
    required this.accent,
    required this.amber,
    required this.rust,
    required this.ghost,
  });

  static const light = LedgerColors(
    paper: Color(0xFFEEE8DC),
    ink: Color(0xFF1C1510),
    dust: Color(0xFF8C7B68),
    rule: Color(0xFFC9BFA8),
    accent: Color(0xFFB85C38),
    amber: Color(0xFFB8863E),
    rust: Color(0xFF7A3B2E),
    ghost: Color(0xFF1C1510),
  );

  static const dark = LedgerColors(
    paper: Color(0xFF15100B),
    ink: Color(0xFFEEE8DC),
    dust: Color(0xFFA6957F),
    rule: Color(0xFF3A2F22),
    accent: Color(0xFFC9714A),
    amber: Color(0xFFD3A15C),
    rust: Color(0xFFB2543F),
    ghost: Color(0xFFEEE8DC),
  );

  @override
  LedgerColors copyWith({
    Color? paper,
    Color? ink,
    Color? dust,
    Color? rule,
    Color? accent,
    Color? amber,
    Color? rust,
    Color? ghost,
  }) {
    return LedgerColors(
      paper: paper ?? this.paper,
      ink: ink ?? this.ink,
      dust: dust ?? this.dust,
      rule: rule ?? this.rule,
      accent: accent ?? this.accent,
      amber: amber ?? this.amber,
      rust: rust ?? this.rust,
      ghost: ghost ?? this.ghost,
    );
  }

  @override
  LedgerColors lerp(ThemeExtension<LedgerColors>? other, double t) {
    if (other is! LedgerColors) return this;
    return LedgerColors(
      paper: Color.lerp(paper, other.paper, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      dust: Color.lerp(dust, other.dust, t)!,
      rule: Color.lerp(rule, other.rule, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      amber: Color.lerp(amber, other.amber, t)!,
      rust: Color.lerp(rust, other.rust, t)!,
      ghost: Color.lerp(ghost, other.ghost, t)!,
    );
  }
}

extension LedgerColorsX on BuildContext {
  LedgerColors get ledger => Theme.of(this).extension<LedgerColors>()!;
}

/// "Ghosted" renders as literally faded ink — thematically apt.
Color statusInk(LedgerColors c, String status) {
  final s = status.toLowerCase();
  if (s.contains('interview')) return c.amber;
  if (s.contains('accept')) return c.accent;
  if (s.contains('reject')) return c.rust;
  if (s.contains('ghost')) return c.ink.withOpacity(0.35);
  return c.dust; // Applied / default
}

class AppTheme {
  static ThemeData get light => _build(Brightness.light, LedgerColors.light);
  static ThemeData get dark => _build(Brightness.dark, LedgerColors.dark);

  static ThemeData _build(Brightness brightness, LedgerColors colors) {
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: colors.paper,
      splashFactory: InkRipple.splashFactory,
      dividerColor: colors.rule,
      colorScheme: ColorScheme.fromSeed(
        seedColor: colors.accent,
        brightness: brightness,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: colors.paper,
        foregroundColor: colors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      extensions: [colors],
    );
  }
}

/// ---------------------------------------------------------------------
/// App root
/// ---------------------------------------------------------------------
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _mode = ThemeMode.light;

  void _toggleTheme() {
    setState(() {
      _mode = _mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Career Ledger',
      debugShowCheckedModeBanner: false,
      themeMode: _mode,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: JobBoardHome(themeMode: _mode, onToggleTheme: _toggleTheme),
    );
  }
}

/// ---------------------------------------------------------------------
/// Data model
/// ---------------------------------------------------------------------
class JobApplication {
  final String date;
  final String company;
  final String status;

  JobApplication({
    required this.date,
    required this.company,
    required this.status,
  });
}

/// ---------------------------------------------------------------------
/// Home shell — ledger sidebar (wide) / flat bottom nav (narrow)
/// ---------------------------------------------------------------------
class JobBoardHome extends StatefulWidget {
  final ThemeMode themeMode;
  final VoidCallback onToggleTheme;

  const JobBoardHome({
    super.key,
    required this.themeMode,
    required this.onToggleTheme,
  });

  @override
  State<JobBoardHome> createState() => _JobBoardHomeState();
}

class _JobBoardHomeState extends State<JobBoardHome> {
  final String sheetUrl =
      "https://docs.google.com/spreadsheets/d/1gxVDStNs73kl6ZU5inQSI0aBz4yFiD68acK9PTC5e7s/export?format=csv";

  List<JobApplication> jobs = [];
  Map<String, int> stats = {};
  bool isLoading = true;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchSheetData();
  }

  Future<void> fetchSheetData() async {
    setState(() => isLoading = true);

    try {
      final response = await http.get(Uri.parse(sheetUrl));

      if (response.statusCode == 200) {
        final rows = response.body
            .split('\n')
            .map((line) => line.split(','))
            .toList();

        final tempJobs = <JobApplication>[];
        final tempStats = <String, int>{
          'Applied': 0,
          'Interviewing': 0,
          'Ghosted': 0,
          'Accepted': 0,
          'Rejected': 0,
        };

        for (var i = 1; i < rows.length; i++) {
          if (rows[i].length >= 3) {
            final date = rows[i][0].trim();
            final company = rows[i][1].trim();
            final status = rows[i][2].trim();

            if (company.isNotEmpty) {
              tempJobs.add(
                JobApplication(date: date, company: company, status: status),
              );

              final safeStatus = status.isNotEmpty
                  ? '${status[0].toUpperCase()}${status.substring(1).toLowerCase()}'
                  : 'Applied';

              tempStats[safeStatus] = (tempStats[safeStatus] ?? 0) + 1;
            }
          }
        }

        setState(() {
          jobs = tempJobs.reversed.toList();
          stats = tempStats;
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      debugPrint("Error fetching data: $e");
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lc = context.ledger;

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
        systemNavigationBarColor: lc.paper,
        systemNavigationBarIconBrightness: isDark
            ? Brightness.light
            : Brightness.dark,
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 900;

        final body = Column(
          children: [
            _TopStrip(isSyncing: isLoading),
            Expanded(
              child: isLoading
                  ? Center(
                      child: SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 1.6,
                          color: lc.accent,
                        ),
                      ),
                    )
                  : AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: _selectedIndex == 0
                          ? _DashboardView(
                              key: const ValueKey('dashboard'),
                              jobs: jobs,
                              stats: stats,
                              onRefresh: fetchSheetData,
                            )
                          : _ApplicationsView(
                              key: const ValueKey('applications'),
                              jobs: jobs,
                              onRefresh: fetchSheetData,
                            ),
                    ),
            ),
          ],
        );

        if (isWide) {
          return Scaffold(
            backgroundColor: lc.paper,
            body: Row(
              children: [
                _LedgerSidebar(
                  selectedIndex: _selectedIndex,
                  onSelect: (i) => setState(() => _selectedIndex = i),
                  isDark: isDark,
                  onToggleTheme: widget.onToggleTheme,
                ),
                Container(width: 1, color: lc.rule),
                Expanded(child: SafeArea(child: body)),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: lc.paper,
          appBar: AppBar(
            title: Text(
              'CAREER LEDGER',
              style: TextStyle(
                fontFamily: 'IBMPlexMono',
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: 2.2,
                color: lc.ink,
              ),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  isDark ? Icons.wb_sunny_outlined : Icons.nightlight_round,
                  size: 18,
                ),
                tooltip: isDark
                    ? 'Switch to day ledger'
                    : 'Switch to night ledger',
                onPressed: widget.onToggleTheme,
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: body,
          bottomNavigationBar: _LedgerBottomNav(
            selectedIndex: _selectedIndex,
            onSelect: (i) => setState(() => _selectedIndex = i),
          ),
        );
      },
    );
  }
}

/// ---------------------------------------------------------------------
/// Top strip — date + sync pulse, echoes the reference screen's header
/// ---------------------------------------------------------------------
class _TopStrip extends StatefulWidget {
  final bool isSyncing;
  const _TopStrip({required this.isSyncing});

  @override
  State<_TopStrip> createState() => _TopStripState();
}

class _TopStripState extends State<_TopStrip>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  String _pad(int v) => v.toString().padLeft(2, '0');

  String _headerDate() {
    const days = ['SUN', 'MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT'];
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];
    final d = DateTime.now();
    return '${days[d.weekday % 7]}  ${_pad(d.day)} ${months[d.month - 1]} ${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 20, 28, 0),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _headerDate(),
                style: TextStyle(
                  fontFamily: 'IBMPlexMono',
                  color: lc.ink,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.8,
                ),
              ),
              Row(
                children: [
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (context, _) => Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: widget.isSyncing
                            ? lc.accent.withOpacity(0.35 + _pulse.value * 0.65)
                            : lc.accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    widget.isSyncing ? 'SYNCING' : 'SYNCED',
                    style: TextStyle(
                      fontFamily: 'IBMPlexMono',
                      color: lc.dust,
                      fontSize: 9,
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: lc.rule),
        ],
      ),
    );
  }
}

/// ---------------------------------------------------------------------
/// Sidebar (wide layout)
/// ---------------------------------------------------------------------
class _LedgerSidebar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final bool isDark;
  final VoidCallback onToggleTheme;

  const _LedgerSidebar({
    required this.selectedIndex,
    required this.onSelect,
    required this.isDark,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;
    return Container(
      width: 240,
      color: lc.paper,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 28),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: lc.ink,
                    border: Border.all(color: lc.rule),
                  ),
                  child: Text(
                    'C',
                    style: TextStyle(
                      fontFamily: 'PlayfairDisplay',
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                      color: lc.paper,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CAREER',
                        style: TextStyle(
                          fontFamily: 'IBMPlexMono',
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2.2,
                          color: lc.ink,
                        ),
                      ),
                      Text(
                        'LEDGER',
                        style: TextStyle(
                          fontFamily: 'IBMPlexMono',
                          fontSize: 8,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 3,
                          color: lc.dust,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            height: 1,
            color: lc.rule,
          ),
          const SizedBox(height: 8),
          _navRow(context, label: 'DASHBOARD', index: 0),
          _navRow(context, label: 'APPLICATIONS', index: 1),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            height: 1,
            color: lc.rule,
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: _ThemeToggleRow(isDark: isDark, onToggle: onToggleTheme),
          ),
        ],
      ),
    );
  }

  Widget _navRow(
    BuildContext context, {
    required String label,
    required int index,
  }) {
    final lc = context.ledger;
    final selected = index == selectedIndex;
    return InkWell(
      onTap: () => onSelect(index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: selected ? lc.accent : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? lc.accent : lc.rule,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'IBMPlexMono',
                fontSize: 11,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                letterSpacing: 1.8,
                color: selected ? lc.ink : lc.dust,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeToggleRow extends StatelessWidget {
  final bool isDark;
  final VoidCallback onToggle;
  const _ThemeToggleRow({required this.isDark, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;
    return InkWell(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: lc.rule, width: 1)),
        ),
        child: Row(
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: lc.rule),
              ),
              child: Icon(
                isDark ? Icons.nightlight_round : Icons.wb_sunny_outlined,
                size: 13,
                color: lc.dust,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                isDark ? 'NIGHT LEDGER' : 'DAY LEDGER',
                style: TextStyle(
                  fontFamily: 'IBMPlexMono',
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.6,
                  color: lc.ink,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------
/// Bottom nav (narrow layout) — flat, mono, no pills or shadows
/// ---------------------------------------------------------------------
class _LedgerBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  const _LedgerBottomNav({required this.selectedIndex, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;
    return Container(
      decoration: BoxDecoration(
        color: lc.paper,
        border: Border(top: BorderSide(color: lc.rule)),
      ),
      padding: const EdgeInsets.only(top: 10),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: _tab(context, 'DASHBOARD', Icons.dashboard_outlined, 0),
            ),
            Expanded(
              child: _tab(context, 'APPLICATIONS', Icons.list_alt_outlined, 1),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tab(BuildContext context, String label, IconData icon, int index) {
    final lc = context.ledger;
    final selected = index == selectedIndex;
    return InkWell(
      onTap: () => onSelect(index),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: selected ? lc.accent : lc.dust),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: 'IBMPlexMono',
                fontSize: 8.5,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
                color: selected ? lc.ink : lc.dust,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------
/// Decorative ghost watermark letter, per the reference screen's motif
/// ---------------------------------------------------------------------
class _GhostLetter extends StatelessWidget {
  final String letter;
  final double size;
  const _GhostLetter(this.letter, {this.size = 160});

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;
    return IgnorePointer(
      child: Text(
        letter,
        style: TextStyle(
          fontFamily: 'PlayfairDisplay',
          fontStyle: FontStyle.italic,
          fontSize: size,
          height: 1,
          color: lc.ghost.withOpacity(0.045),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String ghostLetter;
  const _SectionHeader({required this.title, required this.ghostLetter});

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 24, 28, 10),
      child: ClipRect(
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: -6,
              top: -34,
              child: _GhostLetter(ghostLetter, size: 130),
            ),
            Text(
              '$title.',
              style: TextStyle(
                fontFamily: 'PlayfairDisplay',
                fontStyle: FontStyle.italic,
                fontWeight: FontWeight.w700,
                fontSize: 30,
                letterSpacing: -1,
                color: lc.ink,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------
/// Dashboard: ledger stat rows + donut + monthly bar chart
/// ---------------------------------------------------------------------
class _DashboardView extends StatelessWidget {
  final List<JobApplication> jobs;
  final Map<String, int> stats;
  final Future<void> Function() onRefresh;

  const _DashboardView({
    super.key,
    required this.jobs,
    required this.stats,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;
    final total = jobs.length;
    final accepted = stats['Accepted'] ?? 0;
    final interviewing = stats['Interviewing'] ?? 0;
    final rejected = stats['Rejected'] ?? 0;
    final responseRate = total == 0
        ? 0.0
        : ((accepted + interviewing + rejected) / total) * 100;

    return RefreshIndicator(
      onRefresh: onRefresh,
      color: lc.accent,
      backgroundColor: lc.paper,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          const SliverToBoxAdapter(
            child: _SectionHeader(title: 'Overview', ghostLetter: 'O'),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 4, 28, 8),
              child: LayoutBuilder(
                builder: (context, cts) {
                  final rows = [
                    _LedgerStat(
                      icon: Icons.folder_open_rounded,
                      label: 'TOTAL APPLICATIONS',
                      value: '$total',
                      valueColor: lc.ink,
                    ),
                    _LedgerStat(
                      icon: Icons.forum_outlined,
                      label: 'INTERVIEWING',
                      value: '$interviewing',
                      valueColor: lc.amber,
                    ),
                    _LedgerStat(
                      icon: Icons.check_circle_outline,
                      label: 'ACCEPTED',
                      value: '$accepted',
                      valueColor: lc.accent,
                    ),
                    _LedgerStat(
                      icon: Icons.trending_up_rounded,
                      label: 'RESPONSE RATE',
                      value: '${responseRate.toStringAsFixed(0)}%',
                      valueColor: lc.ink,
                    ),
                  ];
                  if (cts.maxWidth >= 640) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: Column(children: [rows[0], rows[1]])),
                        const SizedBox(width: 32),
                        Expanded(child: Column(children: [rows[2], rows[3]])),
                      ],
                    );
                  }
                  return Column(children: rows);
                },
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(28, 16, 28, 8),
              child: LayoutBuilder(
                builder: (context, cts) {
                  final isWide = cts.maxWidth >= 760;
                  final donut = _LedgerPanel(
                    title: 'By status',
                    child: _StatusDonut(stats: stats, total: total),
                  );
                  final bar = _LedgerPanel(
                    title: 'Applications over time',
                    child: _MonthlyBarChart(jobs: jobs),
                  );
                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: donut),
                        const SizedBox(width: 20),
                        Expanded(flex: 2, child: bar),
                      ],
                    );
                  }
                  return Column(
                    children: [donut, const SizedBox(height: 20), bar],
                  );
                },
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _LedgerStat extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color valueColor;

  const _LedgerStat({
    required this.icon,
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: lc.rule, width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: lc.rule),
            ),
            child: Icon(icon, size: 14, color: lc.dust),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'IBMPlexMono',
                fontSize: 9.5,
                letterSpacing: 1.4,
                fontWeight: FontWeight.w600,
                color: lc.dust,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'IBMPlexMono',
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _LedgerPanel extends StatelessWidget {
  final String title;
  final Widget child;
  const _LedgerPanel({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;
    return Container(
      height: 260,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(border: Border.all(color: lc.rule)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: TextStyle(
              fontFamily: 'IBMPlexMono',
              fontSize: 10,
              fontWeight: FontWeight.w700,
              letterSpacing: 2,
              color: lc.dust,
            ),
          ),
          const SizedBox(height: 6),
          Container(height: 1, width: 28, color: lc.accent),
          const SizedBox(height: 14),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _StatusDonut extends StatelessWidget {
  final Map<String, int> stats;
  final int total;

  const _StatusDonut({required this.stats, required this.total});

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;
    final entries = <MapEntry<String, Color>>[
      MapEntry('Applied', lc.dust),
      MapEntry('Interviewing', lc.amber),
      MapEntry('Accepted', lc.accent),
      MapEntry('Rejected', lc.rust),
      MapEntry('Ghosted', lc.ink.withOpacity(0.3)),
    ];

    if (total == 0) {
      return Center(
        child: Text(
          'NO DATA YET',
          style: TextStyle(
            fontFamily: 'IBMPlexMono',
            fontSize: 10,
            letterSpacing: 1.6,
            color: lc.dust,
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          flex: 3,
          child: Stack(
            alignment: Alignment.center,
            children: [
              PieChart(
                PieChartData(
                  sectionsSpace: 3,
                  centerSpaceRadius: 38,
                  sections: [
                    for (final e in entries)
                      if ((stats[e.key] ?? 0) > 0)
                        PieChartSectionData(
                          color: e.value,
                          value: (stats[e.key] ?? 0).toDouble(),
                          title: '',
                          radius: 14,
                        ),
                  ],
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$total',
                    style: TextStyle(
                      fontFamily: 'PlayfairDisplay',
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.w700,
                      fontSize: 22,
                      color: lc.ink,
                    ),
                  ),
                  Text(
                    'TOTAL',
                    style: TextStyle(
                      fontFamily: 'IBMPlexMono',
                      fontSize: 8,
                      letterSpacing: 1.6,
                      color: lc.dust,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (final e in entries)
                if ((stats[e.key] ?? 0) > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Container(width: 8, height: 8, color: e.value),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            e.key.toUpperCase(),
                            style: TextStyle(
                              fontFamily: 'IBMPlexMono',
                              fontSize: 9.5,
                              letterSpacing: 1,
                              fontWeight: FontWeight.w600,
                              color: lc.dust,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${stats[e.key]}',
                          style: TextStyle(
                            fontFamily: 'IBMPlexMono',
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: lc.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MonthlyBarChart extends StatelessWidget {
  final List<JobApplication> jobs;
  const _MonthlyBarChart({required this.jobs});

  static const _monthLabels = [
    'JAN',
    'FEB',
    'MAR',
    'APR',
    'MAY',
    'JUN',
    'JUL',
    'AUG',
    'SEP',
    'OCT',
    'NOV',
    'DEC',
  ];

  DateTime? _parseDate(String raw) {
    final iso = DateTime.tryParse(raw);
    if (iso != null) return iso;
    final parts = raw.split('/');
    if (parts.length == 3) {
      final a = int.tryParse(parts[0]);
      final b = int.tryParse(parts[1]);
      final c = int.tryParse(parts[2]);
      if (a != null && b != null && c != null) {
        final year = c < 100 ? 2000 + c : c;
        if (a > 12) return DateTime(year, b, a); // D/M/Y fallback
        return DateTime(year, a, b); // assume M/D/Y
      }
    }
    return null;
  }

  DateTime _keyToDate(String key) {
    final parts = key.split(' ');
    final monthIndex = _monthLabels.indexOf(parts[0]);
    final year = int.tryParse(parts[1]) ?? 0;
    return DateTime(year, monthIndex + 1);
  }

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;

    final counts = <String, int>{};
    final order = <String>[];
    for (final job in jobs) {
      final d = _parseDate(job.date);
      if (d == null) continue;
      final key = '${_monthLabels[d.month - 1]} ${d.year}';
      if (!counts.containsKey(key)) order.add(key);
      counts[key] = (counts[key] ?? 0) + 1;
    }

    if (counts.isEmpty) {
      return Center(
        child: Text(
          'NO DATED ACTIVITY YET',
          style: TextStyle(
            fontFamily: 'IBMPlexMono',
            fontSize: 10,
            letterSpacing: 1.4,
            color: lc.dust,
          ),
        ),
      );
    }

    order.sort((a, b) => _keyToDate(a).compareTo(_keyToDate(b)));
    final visible = order.length > 6 ? order.sublist(order.length - 6) : order;
    final maxVal = visible
        .map((k) => counts[k]!)
        .fold<int>(0, (p, c) => c > p ? c : p);

    return BarChart(
      BarChartData(
        maxY: (maxVal + 1).toDouble(),
        alignment: BarChartAlignment.spaceAround,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: 1,
          getDrawingHorizontalLine: (value) =>
              FlLine(color: lc.rule.withOpacity(0.7), strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= visible.length)
                  return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    visible[i].split(' ').first,
                    style: TextStyle(
                      fontFamily: 'IBMPlexMono',
                      fontSize: 9,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: lc.dust,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                BarTooltipItem(
                  '${rod.toY.toInt()}',
                  TextStyle(
                    fontFamily: 'IBMPlexMono',
                    color: lc.paper,
                    fontWeight: FontWeight.w700,
                    fontSize: 11,
                  ),
                ),
          ),
        ),
        barGroups: [
          for (int i = 0; i < visible.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: counts[visible[i]]!.toDouble(),
                  color: lc.accent,
                  width: 16,
                  borderRadius: BorderRadius.zero,
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// ---------------------------------------------------------------------
/// Applications — a literal ledger of rows, ruled top to bottom
/// ---------------------------------------------------------------------
class _ApplicationsView extends StatelessWidget {
  final List<JobApplication> jobs;
  final Future<void> Function() onRefresh;

  const _ApplicationsView({
    super.key,
    required this.jobs,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: lc.accent,
      backgroundColor: lc.paper,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          const SliverToBoxAdapter(
            child: _SectionHeader(title: 'Applications', ghostLetter: 'A'),
          ),
          if (jobs.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.inbox_outlined, size: 40, color: lc.dust),
                      const SizedBox(height: 12),
                      Text(
                        'NO APPLICATIONS YET',
                        style: TextStyle(
                          fontFamily: 'IBMPlexMono',
                          fontSize: 10,
                          letterSpacing: 1.6,
                          fontWeight: FontWeight.w600,
                          color: lc.dust,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(top: 8, bottom: 40),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) => AnimatedListItem(
                    index: index,
                    child: _LedgerJobRow(job: jobs[index]),
                  ),
                  childCount: jobs.length,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LedgerJobRow extends StatelessWidget {
  final JobApplication job;
  const _LedgerJobRow({required this.job});

  @override
  Widget build(BuildContext context) {
    final lc = context.ledger;
    final color = statusInk(lc, job.status);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: lc.rule, width: 1)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  job.company,
                  style: TextStyle(
                    fontFamily: 'PlayfairDisplay',
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                    color: lc.ink,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Icon(Icons.schedule_outlined, size: 12, color: lc.dust),
                    const SizedBox(width: 5),
                    Text(
                      job.date,
                      style: TextStyle(
                        fontFamily: 'IBMPlexMono',
                        fontSize: 10.5,
                        color: lc.dust,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: 6, height: 6, color: color),
              const SizedBox(width: 8),
              Text(
                job.status.toUpperCase(),
                style: TextStyle(
                  fontFamily: 'IBMPlexMono',
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.4,
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// ---------------------------------------------------------------------
/// Entrance animation (transform + opacity only, per motion guidelines)
/// ---------------------------------------------------------------------
class AnimatedListItem extends StatelessWidget {
  final int index;
  final Widget child;

  const AnimatedListItem({super.key, required this.index, required this.child});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: Duration(milliseconds: 400 + (index * 60).clamp(0, 600)),
      curve: Curves.easeOutQuart,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 24 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: child,
    );
  }
}
