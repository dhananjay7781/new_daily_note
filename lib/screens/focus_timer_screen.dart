import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import '../models/focus_session.dart';
import '../services/focus_session_service.dart';

class FocusTimerScreen extends StatefulWidget {
  const FocusTimerScreen({super.key});

  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _breatheController;
  late AnimationController _rippleController;
  
  late Animation<double> _pulseAnimation;
  late Animation<double> _breatheAnimation;
  late Animation<double> _rippleAnimation;
  
  Timer? _timer;
  final AudioPlayer _audioPlayer = AudioPlayer();
  
  // Timer state
  int _selectedDuration = 25; // minutes
  int _remainingSeconds = 25 * 60;
  FocusSessionType _sessionType = FocusSessionType.work;
  FocusSessionStatus _status = FocusSessionStatus.notStarted;
  
  // Session tracking
  FocusSession? _currentSession;
  DateTime? _sessionStartTime;
  DateTime? _pauseStartTime;
  int _totalPauseTime = 0;
  int _pauseCount = 0;
  
  final TextEditingController _taskController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _loadSessionTypes();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    
    _breatheController = AnimationController(
      duration: const Duration(milliseconds: 4000),
      vsync: this,
    );
    
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    _breatheAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _breatheController,
      curve: Curves.easeInOut,
    ));

    _rippleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rippleController,
      curve: Curves.easeOut,
    ));

    _pulseController.repeat(reverse: true);
  }

  void _loadSessionTypes() {
    _remainingSeconds = _selectedDuration * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    _breatheController.dispose();
    _rippleController.dispose();
    _audioPlayer.dispose();
    _taskController.dispose();
    super.dispose();
  }

  void _startTimer() async {
    if (_status == FocusSessionStatus.notStarted) {
      _sessionStartTime = DateTime.now();
      _currentSession = FocusSession(
        type: _sessionType,
        durationMinutes: _selectedDuration,
        startTime: _sessionStartTime!,
        status: FocusSessionStatus.inProgress,
        taskDescription: _taskController.text.trim().isEmpty ? null : _taskController.text.trim(),
      );
    } else if (_status == FocusSessionStatus.paused) {
      // Resume from pause
      if (_pauseStartTime != null) {
        _totalPauseTime += DateTime.now().difference(_pauseStartTime!).inSeconds;
        _pauseStartTime = null;
      }
    }

    setState(() {
      _status = FocusSessionStatus.inProgress;
    });

    _breatheController.repeat(reverse: true);
    _rippleController.repeat();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _completeSession();
        }
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    _pauseStartTime = DateTime.now();
    _pauseCount++;
    
    setState(() {
      _status = FocusSessionStatus.paused;
    });

    _breatheController.stop();
    _rippleController.stop();
  }

  void _stopTimer() {
    _timer?.cancel();
    
    if (_currentSession != null) {
      final endTime = DateTime.now();
      _currentSession = _currentSession!.copyWith(
        endTime: endTime,
        status: FocusSessionStatus.cancelled,
        pauseCount: _pauseCount,
        totalPauseTimeSeconds: _totalPauseTime,
      );
      
      // Save session
      FocusSessionService.instance.saveFocusSession(_currentSession!);
    }

    _resetTimer();
  }

  void _completeSession() async {
    _timer?.cancel();
    
    final endTime = DateTime.now();
    if (_currentSession != null) {
      _currentSession = _currentSession!.copyWith(
        endTime: endTime,
        status: FocusSessionStatus.completed,
        pauseCount: _pauseCount,
        totalPauseTimeSeconds: _totalPauseTime,
      );
      
      // Save session
      await FocusSessionService.instance.saveFocusSession(_currentSession!);
    }

    setState(() {
      _status = FocusSessionStatus.completed;
    });

    _breatheController.stop();
    _rippleController.stop();

    // Play completion sound
    _playCompletionSound();
    
    // Show completion dialog
    _showCompletionDialog();
  }

  void _resetTimer() {
    setState(() {
      _remainingSeconds = _selectedDuration * 60;
      _status = FocusSessionStatus.notStarted;
      _currentSession = null;
      _sessionStartTime = null;
      _pauseStartTime = null;
      _totalPauseTime = 0;
      _pauseCount = 0;
    });

    _breatheController.stop();
    _rippleController.stop();
  }

  void _playCompletionSound() async {
    try {
      // You can add a sound file to assets and play it here
      // await _audioPlayer.play(AssetSource('sounds/completion.mp3'));
    } catch (e) {
      // Handle audio error gracefully
      print('Audio playback error: $e');
    }
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.celebration, color: Colors.green[600], size: 32),
            const SizedBox(width: 12),
            const Text('Session Complete!'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Congratulations! You completed a ${_selectedDuration}-minute focus session.'),
            const SizedBox(height: 16),
            if (_currentSession?.taskDescription != null) ...[
              Text('Task: ${_currentSession!.taskDescription!}'),
              const SizedBox(height: 8),
            ],
            Text('Pauses: $_pauseCount'),
            if (_totalPauseTime > 0) ...[
              const SizedBox(height: 8),
              Text('Total pause time: ${_formatDuration(_totalPauseTime)}'),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetTimer();
            },
            child: const Text('New Session'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // Go back to previous screen
            },
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: _getGradientColors(),
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      if (_status == FocusSessionStatus.notStarted) ...[
                        _buildSessionSetup(),
                        const SizedBox(height: 32),
                      ],
                      _buildTimerDisplay(),
                      const SizedBox(height: 48),
                      _buildControlButtons(),
                      const SizedBox(height: 32),
                      if (_status != FocusSessionStatus.notStarted)
                        _buildSessionInfo(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Color> _getGradientColors() {
    switch (_status) {
      case FocusSessionStatus.notStarted:
        return [Colors.blue[400]!, Colors.blue[600]!];
      case FocusSessionStatus.inProgress:
        return [Colors.green[400]!, Colors.green[600]!];
      case FocusSessionStatus.paused:
        return [Colors.orange[400]!, Colors.orange[600]!];
      case FocusSessionStatus.completed:
        return [Colors.purple[400]!, Colors.purple[600]!];
      case FocusSessionStatus.cancelled:
        return [Colors.red[400]!, Colors.red[600]!];
    }
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back, color: Colors.white),
          ),
          const Expanded(
            child: Text(
              'Focus Timer',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            onPressed: _showSessionHistory,
            icon: const Icon(Icons.history, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionSetup() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Setup Your Focus Session',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          
          // Session type selector
          const Text('Session Type', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: FocusSessionType.values.map((type) {
              final isSelected = _sessionType == type;
              return ChoiceChip(
                label: Text(FocusSession.getSessionTypeName(type)),
                selected: isSelected,
                onSelected: (selected) {
                  if (selected) {
                    setState(() {
                      _sessionType = type;
                      _selectedDuration = FocusSession.getDefaultDuration(type);
                      _remainingSeconds = _selectedDuration * 60;
                    });
                  }
                },
              );
            }).toList(),
          ),
          
          const SizedBox(height: 20),
          
          // Duration selector
          const Text('Duration (minutes)', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: _selectedDuration.toDouble(),
                  min: 5,
                  max: 120,
                  divisions: 23,
                  label: '$_selectedDuration min',
                  onChanged: (value) {
                    setState(() {
                      _selectedDuration = value.round();
                      _remainingSeconds = _selectedDuration * 60;
                    });
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue[100],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$_selectedDuration min',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // Task description
          const Text('What will you work on? (optional)', style: TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 8),
          TextField(
            controller: _taskController,
            decoration: InputDecoration(
              hintText: 'Enter your task or goal...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              filled: true,
              fillColor: Colors.white,
            ),
            maxLines: 2,
          ),
        ],
      ),
    );
  }

  Widget _buildTimerDisplay() {
    final progress = 1.0 - (_remainingSeconds / (_selectedDuration * 60));
    
    return AnimatedBuilder(
      animation: _pulseAnimation,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Ripple effect
          if (_status == FocusSessionStatus.inProgress)
            AnimatedBuilder(
              animation: _rippleAnimation,
              builder: (context, child) {
                return CustomPaint(
                  size: const Size(280, 280),
                  painter: RipplePainter(_rippleAnimation.value),
                );
              },
            ),
          
          // Main timer circle
          AnimatedBuilder(
            animation: _breatheAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _status == FocusSessionStatus.inProgress 
                    ? _breatheAnimation.value 
                    : 1.0,
                child: CircularPercentIndicator(
                  radius: 120,
                  lineWidth: 12,
                  percent: progress,
                  center: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _formatTime(_remainingSeconds),
                        style: const TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getStatusText(),
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  progressColor: Colors.white,
                  backgroundColor: Colors.white.withOpacity(0.3),
                  circularStrokeCap: CircularStrokeCap.round,
                ),
              );
            },
          ),
        ],
      ),
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: child,
        );
      },
    );
  }

  Widget _buildControlButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (_status != FocusSessionStatus.notStarted) ...[
          FloatingActionButton(
            onPressed: _stopTimer,
            backgroundColor: Colors.red[400],
            child: const Icon(Icons.stop, color: Colors.white),
          ),
        ],
        
        FloatingActionButton.extended(
          onPressed: _getMainButtonAction(),
          backgroundColor: Colors.white,
          foregroundColor: _getGradientColors()[1],
          icon: Icon(_getMainButtonIcon()),
          label: Text(_getMainButtonText()),
        ),
      ],
    );
  }

  Widget _buildSessionInfo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildInfoItem('Session Type', FocusSession.getSessionTypeName(_sessionType)),
              _buildInfoItem('Pauses', '$_pauseCount'),
            ],
          ),
          if (_totalPauseTime > 0) ...[
            const SizedBox(height: 12),
            _buildInfoItem('Pause Time', _formatDuration(_totalPauseTime)),
          ],
          if (_currentSession?.taskDescription != null) ...[
            const SizedBox(height: 12),
            _buildInfoItem('Task', _currentSession!.taskDescription!),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  VoidCallback? _getMainButtonAction() {
    switch (_status) {
      case FocusSessionStatus.notStarted:
        return _startTimer;
      case FocusSessionStatus.inProgress:
        return _pauseTimer;
      case FocusSessionStatus.paused:
        return _startTimer;
      case FocusSessionStatus.completed:
        return _resetTimer;
      case FocusSessionStatus.cancelled:
        return _resetTimer;
    }
  }

  IconData _getMainButtonIcon() {
    switch (_status) {
      case FocusSessionStatus.notStarted:
        return Icons.play_arrow;
      case FocusSessionStatus.inProgress:
        return Icons.pause;
      case FocusSessionStatus.paused:
        return Icons.play_arrow;
      case FocusSessionStatus.completed:
        return Icons.refresh;
      case FocusSessionStatus.cancelled:
        return Icons.refresh;
    }
  }

  String _getMainButtonText() {
    switch (_status) {
      case FocusSessionStatus.notStarted:
        return 'Start Focus';
      case FocusSessionStatus.inProgress:
        return 'Pause';
      case FocusSessionStatus.paused:
        return 'Resume';
      case FocusSessionStatus.completed:
        return 'New Session';
      case FocusSessionStatus.cancelled:
        return 'New Session';
    }
  }

  String _getStatusText() {
    switch (_status) {
      case FocusSessionStatus.notStarted:
        return 'Ready to focus';
      case FocusSessionStatus.inProgress:
        return 'Stay focused!';
      case FocusSessionStatus.paused:
        return 'Paused';
      case FocusSessionStatus.completed:
        return 'Well done!';
      case FocusSessionStatus.cancelled:
        return 'Cancelled';
    }
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    if (minutes > 0) {
      return '${minutes}m ${remainingSeconds}s';
    }
    return '${remainingSeconds}s';
  }

  void _showSessionHistory() {
    // TODO: Implement session history screen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Session history coming soon!')),
    );
  }
}

// Custom painter for ripple effect
class RipplePainter extends CustomPainter {
  final double animationValue;

  RipplePainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = size.width / 2;

    for (int i = 0; i < 3; i++) {
      final radius = maxRadius * animationValue * (1 - i * 0.3);
      final opacity = (1 - animationValue) * (1 - i * 0.3);

      if (radius > 0 && opacity > 0) {
        final paint = Paint()
          ..color = Colors.white.withOpacity(opacity * 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

        canvas.drawCircle(center, radius, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}