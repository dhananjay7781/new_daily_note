import 'package:flutter/material.dart';
import 'package:dailynote/models/note.dart';
import 'package:dailynote/services/cross_platform_database.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:math';

class TreatsRewardsScreen extends StatefulWidget {
  const TreatsRewardsScreen({super.key});

  @override
  State<TreatsRewardsScreen> createState() => _TreatsRewardsScreenState();
}

class _TreatsRewardsScreenState extends State<TreatsRewardsScreen>
    with TickerProviderStateMixin {
  final CrossPlatformDatabaseHelper _dbHelper =
      CrossPlatformDatabaseHelper.instance;
  bool _isEligible = false;
  double _completionRate = 0.0;
  String _currentTreat = '';
  String _treatType = '';
  List<String> _unlockedTreats = [];
  bool _hasRedeemedCurrent = false;
  DateTime? _lastRedemptionTime;
  double _lastCompletionRate = 0.0;
  bool _isLastDayOfMonth = false;

  late AnimationController _celebrationController;
  late AnimationController _treatController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  // Comprehensive list of treats
  // final Map<String, List<String>> _treatCategories = {
  //   'Sweets': [
  //     '🍭 Lollipop',
  //     '🍬 Candy',
  //     '🧁 Cupcake',
  //     '🍪 Cookie',
  //     '🍫 Chocolate Bar',
  //     '🍩 Donut',
  //     '🧊 Ice Cream',
  //     '🍰 Cake Slice',
  //     '🍯 Honey',
  //     '🍮 Pudding',
  //     '🥧 Pie',
  //     '🍊 Orange Candy',
  //     '🍓 Strawberry Treat',
  //     '🍇 Grape Gummies',
  //     '🥞 Pancakes with Syrup',
  //     '🧈 Butter Cookies',
  //     '🍒 Cherry Bonbons',
  //     '🥥 Coconut Sweets',
  //     '🍑 Peach Gummies',
  //     '🍉 Watermelon Candy'
  //   ],
  //   'Desserts': [
  //     '🍨 Ice Cream Sundae',
  //     '🎂 Birthday Cake',
  //     '🍰 Cheesecake',
  //     '🧁 Muffin',
  //     '🥮 Mooncake',
  //     '🍡 Dango',
  //     '🍢 Sweet Skewer',
  //     '🧇 Waffle',
  //     '🥧 Apple Pie',
  //     '🍮 Crème Brûlée',
  //     '🍯 Baklava',
  //     '🍫 Chocolate Mousse',
  //     '🍓 Strawberry Shortcake',
  //     '🥞 French Toast',
  //     '🍊 Orange Sorbet',
  //     '🍇 Grape Tart',
  //     '🥥 Coconut Cake',
  //     '🍑 Peach Cobbler',
  //     '🍉 Watermelon Sorbet',
  //     '🍌 Banana Split'
  //   ],
  //   'Veg Snacks': [
  //     '🥕 Carrot Sticks',
  //     '🥒 Cucumber Slices',
  //     '🍅 Cherry Tomatoes',
  //     '🫒 Olives',
  //     '🥜 Mixed Nuts',
  //     '🍿 Popcorn',
  //     '🥨 Pretzel',
  //     '🥖 Baguette',
  //     '🧀 Cheese Cubes',
  //     '🥑 Avocado Toast',
  //     '🌽 Corn on Cob',
  //     '🫐 Blueberries',
  //     '🍇 Grapes',
  //     '🍎 Apple Slices',
  //     '🍌 Banana',
  //     '🥔 Baked Potato',
  //     '🍋 Lemon Water',
  //     '🥗 Fresh Salad',
  //     '🫑 Bell Pepper Strips',
  //     '🍄 Mushroom Snacks'
  //   ]
  // };
  final Map<String, List<String>> _treatCategories = {
    'Sweets': [
      '🍭 Lollipop',
      '🍬 Candy',
      '🧁 Cupcake',
      '🍪 Cookie',
      '🍫 Chocolate Bar',
      '🍩 Donut',
      '🧊 Ice Cream',
      '🍰 Cake Slice',
      '🍯 Honey',
      '🍮 Pudding',
      '🥧 Pie',
      '🍊 Orange Candy',
      '🍓 Strawberry Treat',
      '🍇 Grape Gummies',
      '🥞 Pancakes with Syrup',
      '🧈 Butter Cookies',
      '🍒 Cherry Bonbons',
      '🥥 Coconut Sweets',
      '🍑 Peach Gummies',
      '🍉 Watermelon Candy',
      '🍮 Rasgulla',
      '🍯 Gulab Jamun',
      '🍨 Kulfi',
      '🍬 Jalebi',
      '🍪 Barfi',
      '🍡 Mysore Pak',
      '🥧 Soan Papdi',
      '🍫 Kaju Katli'
    ],
    'Desserts': [
      '🍨 Ice Cream Sundae',
      '🎂 Birthday Cake',
      '🍰 Cheesecake',
      '🧁 Muffin',
      '🥮 Mooncake',
      '🍡 Dango',
      '🍢 Sweet Skewer',
      '🧇 Waffle',
      '🥧 Apple Pie',
      '🍮 Crème Brûlée',
      '🍯 Baklava',
      '🍫 Chocolate Mousse',
      '🍓 Strawberry Shortcake',
      '🥞 French Toast',
      '🍊 Orange Sorbet',
      '🍇 Grape Tart',
      '🥥 Coconut Cake',
      '🍑 Peach Cobbler',
      '🍉 Watermelon Sorbet',
      '🍌 Banana Split',
      '🍮 Rasmalai',
      '🍰 Peda',
      '🍫 Chocolate Fondue',
      '🍦 Soft Serve',
      '🍧 Shaved Ice'
    ],
    'Veg Snacks': [
      '🥕 Carrot Sticks',
      '🥒 Cucumber Slices',
      '🍅 Cherry Tomatoes',
      '🫒 Olives',
      '🥜 Mixed Nuts',
      '🍿 Popcorn',
      '🥨 Pretzel',
      '🥖 Baguette',
      '🧀 Cheese Cubes',
      '🥑 Avocado Toast',
      '🌽 Corn on Cob',
      '🫐 Blueberries',
      '🍇 Grapes',
      '🍎 Apple Slices',
      '🍌 Banana',
      '🥔 Baked Potato',
      '🍋 Lemon Water',
      '🥗 Fresh Salad',
      '🫑 Bell Pepper Strips',
      '🍄 Mushroom Snacks',
      '🌶️ Stuffed Peppers',
      '🥙 Falafel',
      '🧆 Veg Samosa',
      '🥯 Bagel',
      '🥗 Greek Salad'
    ],
    'Beverages': [
      '☕ Coffee',
      '🍵 Green Tea',
      '🥤 Lemon Soda',
      '🍹 Fruit Punch',
      '🧃 Mango Juice',
      '🍶 Lassi',
      '🍷 Wine',
      '🍸 Cocktail',
      '🥛 Milkshake',
      '🍺 Beer',
      '🥂 Champagne',
      '🍾 Sparkling Water',
      '🧉 Yerba Mate'
    ],
    'Global Snacks': [
      '🍟 French Fries',
      '🌮 Taco',
      '🍔 Hamburger',
      '🥪 Sandwich',
      '🍕 Pizza Slice',
      '🌯 Burrito',
      '🍗 Chicken Nuggets',
      '🍝 Spaghetti',
      '🥧 Meat Pie',
      '🍤 Shrimp Tempura',
      '🍣 Sushi',
      '🥟 Dumplings',
      '🌭 Hot Dog'
    ],
  };

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _checkIfLastDayOfMonth();
    _initializeData();
  }

  Future<void> _initializeData() async {
    await _loadRedemptionData();
    await _checkMonthlyReset();
    await _checkEligibility();
  }

  void _checkIfLastDayOfMonth() {
    final now = DateTime.now();
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
    _isLastDayOfMonth = now.day == lastDayOfMonth.day;
  }

  Future<void> _loadRedemptionData() async {
    final prefs = await SharedPreferences.getInstance();
    _hasRedeemedCurrent = prefs.getBool('has_redeemed_current') ?? false;
    _lastCompletionRate = prefs.getDouble('last_completion_rate') ?? 0.0;
    final lastRedemptionTimestamp = prefs.getInt('last_redemption_time');
    if (lastRedemptionTimestamp != null) {
      _lastRedemptionTime =
          DateTime.fromMillisecondsSinceEpoch(lastRedemptionTimestamp);
    }

    final unlockedTreatsJson = prefs.getStringList('unlocked_treats') ?? [];
    _unlockedTreats = unlockedTreatsJson;
  }

  Future<void> _saveRedemptionData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_redeemed_current', _hasRedeemedCurrent);
    await prefs.setDouble('last_completion_rate', _lastCompletionRate);
    if (_lastRedemptionTime != null) {
      await prefs.setInt(
          'last_redemption_time', _lastRedemptionTime!.millisecondsSinceEpoch);
    }
    await prefs.setStringList('unlocked_treats', _unlockedTreats);

    // Save current month and year for monthly reset
    final now = DateTime.now();
    await prefs.setInt('last_check_month', now.month);
    await prefs.setInt('last_check_year', now.year);
  }

  Future<void> _checkMonthlyReset() async {
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now();
    final lastCheckMonth = prefs.getInt('last_check_month') ?? now.month;
    final lastCheckYear = prefs.getInt('last_check_year') ?? now.year;

    // Reset redemption status if it's a new month
    if (now.month != lastCheckMonth || now.year != lastCheckYear) {
      _hasRedeemedCurrent = false;
      await _saveRedemptionData();
    }
  }

  void _initializeAnimations() {
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _treatController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _treatController,
      curve: Curves.elasticOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _celebrationController,
      curve: Curves.easeInOut,
    ));
  }

  @override
  void dispose() {
    _celebrationController.dispose();
    _treatController.dispose();
    super.dispose();
  }

  Future<void> _checkEligibility() async {
    final notes = await _dbHelper.getAllNotes();
    final totalNotes = notes.length;
    final completedNotes =
        notes.where((note) => note.status == NoteStatus.completed).length;

    if (totalNotes > 0) {
      _completionRate = (completedNotes / totalNotes) * 100;

      // Check if user improved their completion rate since last redemption
      bool canUnlockNewTreat = false;
      if (_hasRedeemedCurrent) {
        // User needs to improve their completion rate by at least 5% or reach 85%
        canUnlockNewTreat = (_completionRate > _lastCompletionRate + 5.0) ||
            (_completionRate >= 85.0 && _lastCompletionRate < 85.0);
        if (canUnlockNewTreat) {
          _hasRedeemedCurrent = false;
          await _saveRedemptionData();
        }
      }

      _isEligible = _completionRate >= 80.0 && !_hasRedeemedCurrent;

      if (_isEligible) {
        _generateRandomTreat();
        _celebrationController.repeat(reverse: true);
        _treatController.forward();
      }
    }

    setState(() {});
  }

  void _generateRandomTreat() {
    final random = Random();
    final categories = _treatCategories.keys.toList();
    _treatType = categories[random.nextInt(categories.length)];
    final treats = _treatCategories[_treatType]!;

    // Ensure no repeats by removing already unlocked treats
    final availableTreats =
        treats.where((treat) => !_unlockedTreats.contains(treat)).toList();

    if (availableTreats.isNotEmpty) {
      _currentTreat = availableTreats[random.nextInt(availableTreats.length)];
    } else {
      // If all treats unlocked, reset and pick again
      _unlockedTreats.clear();
      _currentTreat = treats[random.nextInt(treats.length)];
    }
  }

  Future<void> _redeemTreat() async {
    _unlockedTreats.add(_currentTreat);
    _hasRedeemedCurrent = true;
    _lastRedemptionTime = DateTime.now();
    _lastCompletionRate = _completionRate;
    _isEligible = false;

    await _saveRedemptionData();

    setState(() {});

    // Show success dialog
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🎉 Treat Redeemed!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'You have successfully redeemed: $_currentTreat',
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            const Text(
              'Complete more tasks to unlock new treats!',
              style: TextStyle(fontSize: 14, color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Awesome!'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.orange, Colors.pink, Colors.purple],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Row(
          children: [
            Icon(Icons.cake, color: Colors.white, size: 28),
            SizedBox(width: 12),
            Text(
              'Treats & Rewards',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.orange, Colors.pink, Colors.purple],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Completion Rate Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(
                        'Task Completion Rate',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 120,
                            height: 120,
                            child: CircularProgressIndicator(
                              value: _completionRate / 100,
                              strokeWidth: 12,
                              backgroundColor: Colors.grey[300],
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _isEligible ? Colors.green : Colors.orange,
                              ),
                            ),
                          ),
                          Text(
                            '${_completionRate.toStringAsFixed(1)}%',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: _isEligible ? Colors.green : Colors.orange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _isEligible
                            ? '🎉 Congratulations! You\'ve unlocked treats!'
                            : 'Complete 80% of your tasks to unlock treats',
                        style: TextStyle(
                          fontSize: 16,
                          color: _isEligible ? Colors.green : Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // Main Content
                if (!_isLastDayOfMonth)
                  _buildNotLastDayContent()
                else if (_isEligible)
                  _buildRewardContent()
                else
                  _buildLockedContent(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotLastDayContent() {
    final now = DateTime.now();
    final lastDayOfMonth = DateTime(now.year, now.month + 1, 0);
    final daysUntilLastDay = lastDayOfMonth.day - now.day;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            borderRadius: BorderRadius.circular(25),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                '🗓️',
                style: TextStyle(fontSize: 64),
              ),
              const SizedBox(height: 20),
              Text(
                'Treats Available Soon!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Come back on the last day of the month to unlock treats!',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.blue.withOpacity(0.3)),
                ),
                child: Column(
                  children: [
                    Text(
                      'Next Treats Unlock',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${lastDayOfMonth.day}/${lastDayOfMonth.month}/${lastDayOfMonth.year}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      daysUntilLastDay == 0
                          ? 'Today!'
                          : daysUntilLastDay == 1
                              ? 'Tomorrow'
                              : '$daysUntilLastDay days to go',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Keep completing your tasks to be eligible for treats! 🎯',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[500],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                label: const Text(
                  'Back to Tasks',
                  style: TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 30),

        // Show redeemed treats history even when not last day
        if (_unlockedTreats.isNotEmpty) _buildUnlockedTreats(),
      ],
    );
  }

  Widget _buildRewardContent() {
    return Column(
      children: [
        // Current Treat Card
        AnimatedBuilder(
          animation: _scaleAnimation,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: AnimatedBuilder(
                animation: _rotationAnimation,
                builder: (context, child) {
                  return Transform.rotate(
                    angle: _rotationAnimation.value,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.15),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Your Random Treat!',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            _currentTreat,
                            style: const TextStyle(
                              fontSize: 48,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(
                              color: _getTreatColor(),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _treatType,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () {
                                  _generateRandomTreat();
                                  _treatController.reset();
                                  _treatController.forward();
                                  setState(() {});
                                },
                                icon: const Icon(Icons.refresh,
                                    color: Colors.white),
                                label: const Text(
                                  'New Treat',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.purple,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                              ),
                              ElevatedButton.icon(
                                onPressed: _redeemTreat,
                                icon: const Icon(Icons.redeem,
                                    color: Colors.white),
                                label: const Text(
                                  'Redeem',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 20, vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(25),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        const SizedBox(height: 30),

        // Unlocked Treats History
        if (_unlockedTreats.isNotEmpty) _buildUnlockedTreats(),
      ],
    );
  }

  Widget _buildLockedContent() {
    String mainMessage;
    String subMessage;
    String emoji;

    if (_hasRedeemedCurrent && _completionRate >= 80.0) {
      emoji = '🎯';
      mainMessage = 'Treat Already Redeemed!';
      subMessage =
          'You\'ve already redeemed your treat for this achievement level.\n\nIncrease your completion rate by 5% or reach 85% to unlock new treats!';
    } else {
      emoji = '😔';
      mainMessage = 'Ooh oh!';
      subMessage = 'You haven\'t completed more than 80% of your tasks yet!';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 64),
          ),
          const SizedBox(height: 20),
          Text(
            mainMessage,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            subMessage,
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          if (!_hasRedeemedCurrent) ...[
            const SizedBox(height: 20),
            Text(
              'Keep working on your tasks to unlock delicious treats! 🍰🍭🥨',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
          ],
          if (_hasRedeemedCurrent && _lastRedemptionTime != null) ...[
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: Colors.blue.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Text(
                    'Last Redemption',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Date: ${_lastRedemptionTime!.day}/${_lastRedemptionTime!.month}/${_lastRedemptionTime!.year}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  Text(
                    'Completion Rate: ${_lastCompletionRate.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 30),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            label: const Text(
              'Back to Tasks',
              style:
                  TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orange,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(25),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUnlockedTreats() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Your Redeemed Treats Collection 🏆',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Total treats redeemed: ${_unlockedTreats.length}',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _unlockedTreats.map((treat) {
              return Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      treat,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Color _getTreatColor() {
    switch (_treatType) {
      case 'Sweets':
        return Colors.pink;
      case 'Desserts':
        return Colors.orange;
      case 'Veg Snacks':
        return Colors.green;
      default:
        return Colors.purple;
    }
  }
}
