import 'package:dailynote/screens/main_dashboard.dart';
import 'package:dailynote/screens/streak_screen.dart';
import 'package:dailynote/screens/focus_timer_screen.dart';
import 'package:dailynote/screens/mood_tracker_screen.dart';
import 'package:dailynote/screens/data_management_screen.dart';
import 'package:dailynote/services/streak_service.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:dailynote/models/note.dart';
import 'package:dailynote/services/cross_platform_database.dart';
import 'package:dailynote/screens/add_note_screen.dart';
import 'package:dailynote/screens/search_screen.dart';
import 'package:dailynote/screens/category_management_screen.dart';
import 'package:dailynote/screens/developer_info_screen.dart';
import 'package:dailynote/screens/treats_rewards_screen.dart';
import 'package:dailynote/screens/goals_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late DateTime _selectedDate;
  final CrossPlatformDatabaseHelper _dbHelper =
      CrossPlatformDatabaseHelper.instance;
  List<Note> _notes = [];
  int _newCount = 0;
  int _inProgressCount = 0;
  int _completedCount = 0;
  int _onHoldCount = 0;
  int _totalNewCount = 0;
  int _totalInProgressCount = 0;
  int _totalCompletedCount = 0;
  int _totalOnHoldCount = 0;
  NoteStatus? _selectedStatus;

  String get statusTitle {
    if (_selectedStatus == null) return '';
    switch (_selectedStatus!) {
      case NoteStatus.newNote:
        return 'New Tasks';
      case NoteStatus.inProgress:
        return 'Tasks in Progress';
      case NoteStatus.completed:
        return 'Completed Tasks';
      case NoteStatus.hold:
        return 'Tasks on Hold';
      default:
        return '';
    }
  }

  int _getStatusTotalCount(NoteStatus status) {
    switch (status) {
      case NoteStatus.newNote:
        return _totalNewCount;
      case NoteStatus.inProgress:
        return _totalInProgressCount;
      case NoteStatus.completed:
        return _totalCompletedCount;
      case NoteStatus.hold:
        return _totalOnHoldCount;
      default:
        return 0;
    }
  }

  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _loadNotes();
    _updateDailyStreak(); // Update streak when app opens
  }

  Future<void> _updateDailyStreak() async {
    try {
      await StreakService.instance.updateStreakForToday();
    } catch (e) {
      print('Error updating streak: $e');
    }
  }

  Future<void> _loadNotes() async {
    List<Note> notes;
    if (_selectedStatus != null) {
      notes = await _dbHelper.getNotesByStatus(_selectedStatus!);
    } else {
      notes = await _dbHelper.getNotesByDate(_selectedDate);
    }

    // Update today's counts
    final todayNotes = await _dbHelper.getNotesByDate(_selectedDate);

    // Get total counts for each status
    final allNewNotes = await _dbHelper.getNotesByStatus(NoteStatus.newNote);
    final allInProgressNotes =
        await _dbHelper.getNotesByStatus(NoteStatus.inProgress);
    final allCompletedNotes =
        await _dbHelper.getNotesByStatus(NoteStatus.completed);
    final allHoldNotes = await _dbHelper.getNotesByStatus(NoteStatus.hold);

    setState(() {
      _notes = notes;
      // Today's counts
      _newCount =
          todayNotes.where((n) => n.status == NoteStatus.newNote).length;
      _inProgressCount =
          todayNotes.where((n) => n.status == NoteStatus.inProgress).length;
      _completedCount =
          todayNotes.where((n) => n.status == NoteStatus.completed).length;
      _onHoldCount =
          todayNotes.where((n) => n.status == NoteStatus.hold).length;
      // Total counts
      _totalNewCount = allNewNotes.length;
      _totalInProgressCount = allInProgressNotes.length;
      _totalCompletedCount = allCompletedNotes.length;
      _totalOnHoldCount = allHoldNotes.length;
    });
  }

  Future<void> _onNoteStatusChanged(Note note, NoteStatus newStatus) async {
    await _dbHelper.updateNoteStatus(note.id!, newStatus);
    await _loadNotes();
  }

  Future<void> _onNoteDeleted(int id) async {
    await _dbHelper.deleteNote(id);
    await _loadNotes();
  }

  Widget _buildStatusCard(
      String title, int count, Color color, NoteStatus status) {
    final isSelected = _selectedStatus == status;
    final totalCount = _getStatusTotalCount(status);
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedStatus = isSelected ? null : status;
          });
          _loadNotes();
        },
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 4),
          padding: const EdgeInsets.all(12),
          height: 80,
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.1) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: isSelected ? Border.all(color: color, width: 2) : null,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 3,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  title,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    count.toString(),
                    style: TextStyle(
                      color: color,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    ' / ',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    totalCount.toString(),
                    style: TextStyle(
                      color: color.withOpacity(0.7),
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoteCard(Note note) {
    Color statusColor;
    switch (note.status) {
      case NoteStatus.newNote:
        statusColor = Colors.purple;
        break;
      case NoteStatus.inProgress:
        statusColor = Colors.orange;
        break;
      case NoteStatus.completed:
        statusColor = Colors.green;
        break;
      case NoteStatus.hold:
        statusColor = Colors.blue;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        title: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                note.content,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: note.category.color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  note.category.name,
                  style: TextStyle(
                    color: note.category.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                DateFormat('MMM d, y').format(note.date),
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
        trailing: PopupMenuButton<dynamic>(
          onSelected: (dynamic result) {
            if (result is NoteStatus) {
              _onNoteStatusChanged(note, result);
            } else if (result == 'delete') {
              _onNoteDeleted(note.id!);
            }
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<dynamic>>[
            const PopupMenuItem<NoteStatus>(
              value: NoteStatus.newNote,
              child: Text('New'),
            ),
            const PopupMenuItem<NoteStatus>(
              value: NoteStatus.inProgress,
              child: Text('In Progress'),
            ),
            const PopupMenuItem<NoteStatus>(
              value: NoteStatus.completed,
              child: Text('Done'),
            ),
            const PopupMenuItem<NoteStatus>(
              value: NoteStatus.hold,
              child: Text('Hold'),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(
              value: 'delete',
              child: Text('Delete'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: _selectedStatus == null
            ? Text(
                DateFormat('EEEE, MMMM d, y').format(_selectedDate),
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              )
            : Row(
                children: [
                  Flexible(
                    child: Text(
                      statusTitle,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
        actions: [
          if (_selectedStatus == null)
            IconButton(
              icon: const Icon(Icons.calendar_today, color: Colors.black),
              onPressed: () async {
                final selectedDate = await showDatePicker(
                  context: context,
                  initialDate: _selectedDate,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (selectedDate != null) {
                  setState(() {
                    _selectedDate = selectedDate;
                  });
                  await _loadNotes();
                }
              },
            ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SearchScreen(),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.local_fire_department, color: Colors.orange),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const StreakScreen(),
                ),
              );
            },
          ),
        ],
      ),
      drawer:
          // Drawer(
          //   child: StatefulBuilder(
          //     builder: (context, setStateDrawer) {
          //       return ListView(
          //         padding: EdgeInsets.zero,
          //         children: [
          //           const DrawerHeader(
          //             decoration: BoxDecoration(
          //               gradient: LinearGradient(
          //                 colors: [Colors.blue, Colors.purple],
          //                 begin: Alignment.topLeft,
          //                 end: Alignment.bottomRight,
          //               ),
          //             ),
          //             child: Center(
          //               child: Text(
          //                 'Daily Notes',
          //                 style: TextStyle(
          //                   color: Colors.white,
          //                   fontSize: 28,
          //                   fontWeight: FontWeight.bold,
          //                   letterSpacing: 1.2,
          //                 ),
          //                 textAlign: TextAlign.center,
          //               ),
          //             ),
          //           ),
          //           ListTile(
          //             leading: const Icon(Icons.home, color: Colors.green),
          //             title: const Text('Home',
          //                 style: TextStyle(fontWeight: FontWeight.w600)),
          //             onTap: () => Navigator.pop(context),
          //           ),
          //           ListTile(
          //             leading: const Icon(Icons.search, color: Colors.redAccent),
          //             title: const Text('Search Notes',
          //                 style: TextStyle(fontWeight: FontWeight.w600)),
          //             onTap: () {
          //               Navigator.pop(context);
          //               Navigator.push(
          //                 context,
          //                 MaterialPageRoute(
          //                   builder: (context) => const SearchScreen(),
          //                 ),
          //               );
          //             },
          //           ),
          //           ListTile(
          //             leading: const Icon(Icons.category, color: Colors.cyan),
          //             title: const Text('Manage Categories',
          //                 style: TextStyle(fontWeight: FontWeight.w600)),
          //             onTap: () {
          //               Navigator.pop(context);
          //               Navigator.push(
          //                 context,
          //                 MaterialPageRoute(
          //                   builder: (context) => const CategoryManagementScreen(),
          //                 ),
          //               );
          //             },
          //           ),
          //           ListTile(
          //             leading: const Icon(Icons.dashboard, color: Colors.indigo),
          //             title: const Text('Dashboard',
          //                 style: TextStyle(fontWeight: FontWeight.w600)),
          //             onTap: () {
          //               Navigator.pop(context);
          //               Navigator.push(
          //                 context,
          //                 MaterialPageRoute(
          //                   builder: (context) => const MainDashboardPage(),
          //                 ),
          //               );
          //             },
          //           ),
          //           // ExpansionTile(
          //           //   key: ValueKey('goals_expansion_tile'),
          //           //   leading: Icon(
          //           //     Icons.emoji_events,
          //           //     color: Theme.of(context).colorScheme.primary, // dynamic
          //           //     size: 28,
          //           //   ),
          //           //   title: Text(
          //           //     'Goals & Targets',
          //           //     style: const TextStyle(
          //           //       fontWeight: FontWeight.w600,
          //           //       fontSize: 16,
          //           //     ),
          //           //   ),
          //           //   subtitle: const Text('Track your progress'),
          //           //   children: [
          //           //     ListTile(
          //           //       leading: Icon(
          //           //         Icons.dashboard,
          //           //         color: Theme.of(context).colorScheme.secondary,
          //           //       ),
          //           //       title: const Text('Goals Dashboard',
          //           //           style: TextStyle(fontWeight: FontWeight.w500)),
          //           //       onTap: () {
          //           //         Navigator.pop(context);
          //           //         Navigator.push(
          //           //           context,
          //           //           MaterialPageRoute(
          //           //             builder: (context) => GoalsDashboardScreen(),
          //           //           ),
          //           //         );
          //           //       },
          //           //     ),
          //           //     ListTile(
          //           //       leading: Icon(
          //           //         Icons.list_alt,
          //           //         color: Theme.of(context).colorScheme.secondary,
          //           //       ),
          //           //       title: const Text('Manage Goals',
          //           //           style: TextStyle(fontWeight: FontWeight.w500)),
          //           //       onTap: () {
          //           //         Navigator.pop(context);
          //           //         Navigator.push(
          //           //           context,
          //           //           MaterialPageRoute(
          //           //             builder: (context) => GoalsScreen(),
          //           //           ),
          //           //         );
          //           //       },
          //           //     ),
          //           //   ],
          //           // ),
          //           // ListTile(
          //           //   leading: Icon(
          //           //     Icons.dashboard,
          //           //     color: Theme.of(context).colorScheme.secondary,
          //           //   ),
          //           //   title: const Text('Goals Dashboard',
          //           //       style: TextStyle(fontWeight: FontWeight.w500)),
          //           //   onTap: () {
          //           //     Navigator.pop(context);
          //           //     Navigator.push(
          //           //       context,
          //           //       MaterialPageRoute(
          //           //         builder: (context) => GoalsDashboardScreen(),
          //           //       ),
          //           //     );
          //           //   },
          //           // ),
          //           ListTile(
          //             leading: Icon(
          //               Icons.list_alt,
          //               color: Theme.of(context).colorScheme.secondary,
          //             ),
          //             title: const Text('Manage Goals',
          //                 style: TextStyle(fontWeight: FontWeight.w500)),
          //             onTap: () {
          //               Navigator.pop(context);
          //               Navigator.push(
          //                 context,
          //                 MaterialPageRoute(
          //                   builder: (context) => GoalsScreen(),
          //                 ),
          //               );
          //             },
          //           ),
          //           ListTile(
          //             leading: const Icon(Icons.cake, color: Colors.orange),
          //             title: const Text('Treats & Rewards',
          //                 style: TextStyle(fontWeight: FontWeight.w600)),
          //             onTap: () {
          //               Navigator.pop(context);
          //               Navigator.push(
          //                 context,
          //                 MaterialPageRoute(
          //                   builder: (context) => const TreatsRewardsScreen(),
          //                 ),
          //               );
          //             },
          //           ),
          //           ListTile(
          //             leading: const Icon(Icons.person, color: Colors.blue),
          //             title: const Text('Know the Developer',
          //                 style: TextStyle(fontWeight: FontWeight.w600)),
          //             onTap: () {
          //               Navigator.pop(context);
          //               Navigator.push(
          //                 context,
          //                 MaterialPageRoute(
          //                   builder: (context) => const DeveloperInfoScreen(),
          //                 ),
          //               );
          //             },
          //           ),
          //           const Divider(),
          //           Padding(
          //             padding: const EdgeInsets.symmetric(vertical: 16.0),
          //             child: Center(
          //               child: Column(
          //                 children: const [
          //                   // Icon(Icons.note, color: Colors.purple, size: 32),
          //                   // SizedBox(height: 8),
          //                   Text(
          //                     "App Version 1.0.0",
          //                     style: TextStyle(
          //                       color: Colors.grey,
          //                       fontWeight: FontWeight.w500,
          //                       fontSize: 14,
          //                       letterSpacing: 1.1,
          //                     ),
          //                     textAlign: TextAlign.center,
          //                   ),
          //                 ],
          //               ),
          //             ),
          //           ),
          //         ],
          //       );
          //     },
          //   ),
          // ),
          Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.blue, Colors.purple],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Center(
                child: Text(
                  'Daily Notes',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.home, color: Colors.green),
              title: const Text('Home',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () => Navigator.pop(context),
            ),

            ListTile(
              leading: const Icon(Icons.category, color: Colors.cyan),
              title: const Text('Manage Categories',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const CategoryManagementScreen()),
                  );
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.dashboard, color: Colors.indigo),
              title: const Text('Dashboard',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    // ignore: use_build_context_synchronously
                    context,
                    MaterialPageRoute(
                        builder: (context) => const MainDashboardPage()),
                  );
                });
              },
            ),

            // ✅ Added separately (not ExpansionTile)
            // ListTile(
            //   leading: Icon(Icons.dashboard,
            //       color: Theme.of(context).colorScheme.secondary),
            //   title: const Text('Goals Dashboard',
            //       style: TextStyle(fontWeight: FontWeight.w500)),
            //   onTap: () {
            //     Navigator.pop(context);
            //     Future.microtask(() {
            //       Navigator.push(
            //         context,
            //         MaterialPageRoute(
            //             builder: (context) => GoalsDashboardScreen()),
            //       );
            //     });
            //   },
            // ),
            ListTile(
              leading: const Icon(Icons.list_alt, color: Colors.amber),
              title: const Text('Setup a Goals',
                  style: TextStyle(fontWeight: FontWeight.w500)),
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => GoalsScreen()),
                  );
                });
              },
            ),

            ListTile(
              leading: const Icon(Icons.local_fire_department, color: Colors.orange),
              title: const Text('Streak Tracker',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const StreakScreen()),
                  );
                });
              },
            ),

            ListTile(
              leading: const Icon(Icons.timer, color: Colors.blue),
              title: const Text('Focus Timer',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const FocusTimerScreen()),
                  );
                });
              },
            ),

            ListTile(
              leading: const Icon(Icons.mood, color: Colors.pink),
              title: const Text('Mood Tracker',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const MoodTrackerScreen()),
                  );
                });
              },
            ),

            ListTile(
              leading: const Icon(Icons.cake, color: Colors.orange),
              title: const Text('Treats & Rewards',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const TreatsRewardsScreen()),
                  );
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.storage, color: Colors.purple),
              title: const Text('Data',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const DataManagementScreen()),
                  );
                });
              },
            ),
            ListTile(
              leading: const Icon(Icons.person, color: Colors.blue),
              title: const Text('Know the Developer',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                Future.microtask(() {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const DeveloperInfoScreen()),
                  );
                });
              },
            ),
            const Divider(),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16.0),
              child: Center(
                child: Text(
                  "App Version 1.0.3",
                  style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                    letterSpacing: 1.1,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Status summary cards
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: LayoutBuilder(
              builder: (context, constraints) {
                // For smaller screens, use a 2x2 grid
                if (constraints.maxWidth < 400) {
                  return Column(
                    children: [
                      Row(
                        children: [
                          _buildStatusCard('New', _newCount, Colors.purple,
                              NoteStatus.newNote),
                          const SizedBox(width: 8),
                          _buildStatusCard('Progress', _inProgressCount,
                              Colors.orange, NoteStatus.inProgress),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildStatusCard('Done', _completedCount,
                              Colors.green, NoteStatus.completed),
                          const SizedBox(width: 8),
                          _buildStatusCard('On Hold', _onHoldCount, Colors.blue,
                              NoteStatus.hold),
                        ],
                      ),
                    ],
                  );
                }
                // For larger screens, use a single row
                return Row(
                  children: [
                    _buildStatusCard(
                        'New', _newCount, Colors.purple, NoteStatus.newNote),
                    _buildStatusCard('In Progress', _inProgressCount,
                        Colors.orange, NoteStatus.inProgress),
                    _buildStatusCard('Done', _completedCount, Colors.green,
                        NoteStatus.completed),
                    _buildStatusCard(
                        'On Hold', _onHoldCount, Colors.blue, NoteStatus.hold),
                  ],
                );
              },
            ),
          ),
          // Notes list
          Expanded(
            child: _notes.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          _selectedStatus == null
                              ? 'No notes for ${DateFormat('MMM d').format(_selectedDate)}'
                              : 'No ${statusTitle.toLowerCase()} available',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _selectedStatus == null
                              ? 'Tap the + button to add your first note'
                              : 'Tap the + button to add a new note',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      // Today's notes section
                      if (_notes.any((note) => _isToday(note.date)))
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(
                                'Today',
                                style: TextStyle(
                                  color: Colors.grey[800],
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            ..._notes
                                .where((note) => _isToday(note.date))
                                .map((note) => _buildNoteCard(note)),
                          ],
                        ),
                      // Previous notes section
                      if (_notes.any((note) => !_isToday(note.date)))
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 8.0),
                              child: Text(
                                'Previous',
                                style: TextStyle(
                                  color: Colors.grey[800],
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            ..._notes
                                .where((note) => !_isToday(note.date))
                                .map((note) => _buildNoteCard(note)),
                          ],
                        ),
                    ],
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blue,
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => AddNoteScreen(selectedDate: _selectedDate),
            ),
          );
          if (result == true) {
            await _loadNotes();
          }
        },
        label: const Text('Add Note', style: TextStyle(color: Colors.white)),
        icon: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
