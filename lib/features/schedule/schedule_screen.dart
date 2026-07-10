import 'package:flutter/material.dart';
import '../../core/widgets/top_app_bar.dart';
import '../../theme/app_text_styles.dart';
import '../../theme/theme_extensions.dart';
import 'widgets/date_strip.dart';
import 'widgets/tab_switcher.dart';
import 'widgets/timeline_item.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  int _activeTab = 0;

  static const _dailyEvents = [
    TimelineEvent(
      time: '09:00',
      type: ClassType.lecture,
      title: 'Advanced Algorithmics',
      locationIcon: Icons.location_on_outlined,
      location: 'Building A \u2022 Room 302',
    ),
    TimelineEvent(
      time: '11:30',
      type: ClassType.lab,
      title: 'Human-Computer Interaction',
      locationIcon: Icons.science_outlined,
      location: 'Tech Hub \u2022 Station 12',
    ),
    TimelineEvent(
      time: '13:00',
      type: ClassType.free,
      title: 'Lunch Break & Networking',
      isFree: true,
    ),
    TimelineEvent(
      time: '14:00',
      type: ClassType.seminar,
      title: 'Digital Marketing Theory',
      locationIcon: Icons.group_outlined,
      location: 'Main Hall \u2022 Level 1',
    ),
  ];

  static const _examEvents = [
    TimelineEvent(
      time: 'May 28',
      type: ClassType.lecture,
      title: 'Algorithm Design — Sessional',
      locationIcon: Icons.location_on_outlined,
      location: 'Exam Hall A',
    ),
    TimelineEvent(
      time: 'Jun 02',
      type: ClassType.lecture,
      title: 'Operating Systems — Final',
      locationIcon: Icons.location_on_outlined,
      location: 'Block C \u2022 Room 101',
    ),
    TimelineEvent(
      time: 'Jun 08',
      type: ClassType.seminar,
      title: 'Database Systems — Final',
      locationIcon: Icons.location_on_outlined,
      location: 'Exam Hall B',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final events = _activeTab == 0 ? _dailyEvents : _examEvents;

    return Scaffold(
      backgroundColor: c.surface,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            titleSpacing: 20,
            backgroundColor: c.surface,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: 0,
            automaticallyImplyLeading: false,
            floating: true,
            snap: true,
            expandedHeight: 60,
            title: Text(
              'StudentHub',
              style: AppTextStyles.headlineLgMobile(color: c.primary),
            ),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 20),
                child: AppBarMenuButton(),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const DateStrip(),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: TabSwitcher(
                    tabs: const ['Daily Classes', 'Exam Dates'],
                    onTabChanged: (i) => setState(() => _activeTab = i),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          SliverFillRemaining(
            child: Stack(
              children: [
                Positioned(
                  left: 20 + 46,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 1,
                    color: c.outlineVariant.withValues(alpha: 0.3),
                  ),
                ),
                ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  itemCount: events.length,
                  itemBuilder: (context, i) {
                    return TimelineItem(
                      event: events[i],
                      isFirst: i == 0,
                      isLast: i == events.length - 1,
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
