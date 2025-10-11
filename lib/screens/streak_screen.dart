import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import '../models/streak_data.dart';
import '../services/streak_service.dart';

class StreakScreen extends StatefulWidget {
  const StreakScreen({super.key});

  @override
  State<StreakScreen> createState() => _StreakScreenState();
}

class _StreakScreenState extends State<StreakScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleController;
  late AnimationController _rotationController;
  late AnimationController _fadeController;
  late AnimationController _slideController;
  
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  late ConfettiController _confettiController;
  
  StreakData? _streakData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadStreakData();
  }

  void _initializeAnimations() {
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _rotationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.easeInOut,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeIn,
    ));

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutCubic,
    ));

    _confettiController = ConfettiController(duration: const Duration(seconds: 2));
  }

  Future<void> _loadStreakData() async {
    final streakData = await StreakService.instance.getStreakData();
    setState(() {
      _streakData = streakData;
      _isLoading = false;
    });
    
    // Start animations
    _fadeController.forward();
    await Future.delayed(const Duration(milliseconds: 200));
    _slideController.forward();
    await Future.delayed(const Duration(milliseconds: 300));
    _scaleController.forward();
    
    // Show confetti for good streaks
    if (streakData.currentStreak >= 3) {
      _confettiController.play();
    }
    
    // Start rotation animation
    _rotationController.repeat();
  }

  @override
  void dispose() {
    _scaleController.dispose();
    _rotationController.dispose();
    _fadeController.dispose();
    _slideController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.deepPurple[400]!,
              Colors.purple[300]!,
              Colors.pink[200]!,
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Confetti
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confettiController,
                  blastDirection: 1.5708, // radians for downward
                  maxBlastForce: 5,
                  minBlastForce: 2,
                  emissionFrequency: 0.05,
                  numberOfParticles: 50,
                  gravity: 0.1,
                ),
              ),
              
              // Main content
              _isLoading
                  ? const Center(child: CircularProgressIndicator(color: Colors.white))
                  : _buildStreakContent(),
                  
              // App bar
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: AppBar(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    iconTheme: const IconThemeData(color: Colors.white),
                    title: const Text(
                      'Your Streak',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    centerTitle: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStreakContent() {
    if (_streakData == null) return const SizedBox();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 100, 24, 24),
      child: Column(
        children: [
          // Main streak display
          SlideTransition(
            position: _slideAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: _buildMainStreakCard(),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Statistics cards
          FadeTransition(
            opacity: _fadeAnimation,
            child: _buildStatisticsSection(),
          ),
          
          const SizedBox(height: 32),
          
          // Motivational section
          SlideTransition(
            position: _slideAnimation,
            child: _buildMotivationalSection(),
          ),
          
          const SizedBox(height: 24),
          
          // Calendar view
          FadeTransition(
            opacity: _fadeAnimation,
            child: _buildStreakCalendar(),
          ),
        ],
      ),
    );
  }

  Widget _buildMainStreakCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          // Rotating fire emoji for current streak
          RotationTransition(
            turns: _rotationAnimation,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.orange[100],
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  StreakData.getStreakEmoji(_streakData!.currentStreak),
                  style: const TextStyle(fontSize: 60),
                ),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          Text(
            '${_streakData!.currentStreak}',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple[600],
            ),
          ),
          
          Text(
            _streakData!.currentStreak == 1 ? 'Day Streak' : 'Days Streak',
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          
          const SizedBox(height: 16),
          
          Text(
            StreakData.getStreakMessage(_streakData!.currentStreak),
            style: TextStyle(
              fontSize: 16,
              color: Colors.deepPurple[400],
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStatisticsSection() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Longest Streak',
            '${_streakData!.longestStreak}',
            Icons.emoji_events,
            Colors.amber,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildStatCard(
            'Total Active Days',
            '${_streakData!.totalDaysActive}',
            Icons.calendar_today,
            Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationalSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          Icon(
            Icons.favorite,
            color: Colors.red[400],
            size: 32,
          ),
          const SizedBox(height: 12),
          Text(
            'Keep Going!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _getMotivationalText(),
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildStreakCalendar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Recent Activity',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.deepPurple[600],
            ),
          ),
          const SizedBox(height: 16),
          _buildCalendarGrid(),
        ],
      ),
    );
  }

  Widget _buildCalendarGrid() {
    final today = DateTime.now();
    final days = <Widget>[];
    
    // Show last 14 days
    for (int i = 13; i >= 0; i--) {
      final date = today.subtract(Duration(days: i));
      final isActive = i < _streakData!.currentStreak;
      final isToday = i == 0;
      
      days.add(_buildCalendarDay(date, isActive, isToday));
    }
    
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: days,
    );
  }

  Widget _buildCalendarDay(DateTime date, bool isActive, bool isToday) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: isActive 
            ? (isToday ? Colors.deepPurple[600] : Colors.green[400])
            : Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
        border: isToday 
            ? Border.all(color: Colors.deepPurple[300]!, width: 2)
            : null,
      ),
      child: Center(
        child: Text(
          '${date.day}',
          style: TextStyle(
            color: isActive ? Colors.white : Colors.grey[600],
            fontWeight: isToday ? FontWeight.bold : FontWeight.w500,
            fontSize: 12,
          ),
        ),
      ),
    );
  }

  String _getMotivationalText() {
    final streak = _streakData!.currentStreak;
    
    if (streak == 0) {
      return "Every expert was once a beginner. Start your journey today and build momentum one day at a time!";
    } else if (streak < 7) {
      return "Great start! You're building a powerful habit. Consistency is the key to achieving your goals.";
    } else if (streak < 30) {
      return "Amazing! You're on fire! Your dedication is paying off. Keep pushing forward!";
    } else if (streak < 100) {
      return "Incredible! You're unstoppable! Your commitment is truly inspiring. You're creating lasting change!";
    } else {
      return "LEGENDARY! You're a true champion! Your dedication and consistency are absolutely remarkable!";
    }
  }
}