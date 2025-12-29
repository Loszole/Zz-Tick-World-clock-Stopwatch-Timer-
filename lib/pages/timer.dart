import 'package:flutter/material.dart';
import 'dart:async';

class TimerPage extends StatefulWidget {
  const TimerPage({super.key});

  @override
  State<TimerPage> createState() => _TimerPageState();
}

class _TimerPageState extends State<TimerPage> {
  // Current Countdown Values
  int selectedHour = 0;
  int selectedMinute = 15;
  int selectedSecond = 0;

  // Values to remember where we started (for the Reset feature)
  int initialHour = 0;
  int initialMinute = 15;
  int initialSecond = 0;

  late FixedExtentScrollController hourController;
  late FixedExtentScrollController minuteController;
  late FixedExtentScrollController secondController;

  Timer? _timer;
  bool _isRunning = false;

  List<Map<String, dynamic>> frequentlyUsed = [
    {'label': 'Brush teeth', 'duration': const Duration(minutes: 2)},
    {'label': 'Boil eggs', 'duration': const Duration(minutes: 10)},
    {'label': 'Facial mask', 'duration': const Duration(minutes: 15)},
    {'label': 'Nap', 'duration': const Duration(minutes: 30)},
  ];

  @override
  void initState() {
    super.initState();
    hourController = FixedExtentScrollController(initialItem: selectedHour);
    minuteController = FixedExtentScrollController(initialItem: selectedMinute);
    secondController = FixedExtentScrollController(initialItem: selectedSecond);
    
    // Set initial memory
    initialHour = selectedHour;
    initialMinute = selectedMinute;
    initialSecond = selectedSecond;
  }

  // --- TIMER LOGIC ---

  void _toggleTimer() {
    if (_isRunning) {
      _stopTimer();
    } else {
      // If we are starting from 0, don't do anything
      if (selectedHour == 0 && selectedMinute == 0 && selectedSecond == 0) return;
      
      // If we are starting fresh (not resuming), save the starting point
      if (!_hasMovedFromInitial) {
        initialHour = selectedHour;
        initialMinute = selectedMinute;
        initialSecond = selectedSecond;
      }
      _startTimer();
    }
  }

  void _startTimer() {
    setState(() => _isRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (selectedSecond > 0) {
            selectedSecond--;
            secondController.animateToItem(selectedSecond, duration: const Duration(milliseconds: 300), curve: Curves.linear);
          } else if (selectedMinute > 0) {
            selectedMinute--;
            selectedSecond = 59;
            minuteController.animateToItem(selectedMinute, duration: const Duration(milliseconds: 300), curve: Curves.linear);
            secondController.animateToItem(59, duration: const Duration(milliseconds: 300), curve: Curves.linear);
          } else if (selectedHour > 0) {
            selectedHour--;
            selectedMinute = 59;
            selectedSecond = 59;
            hourController.animateToItem(selectedHour, duration: const Duration(milliseconds: 300), curve: Curves.linear);
            minuteController.animateToItem(59, duration: const Duration(milliseconds: 300), curve: Curves.linear);
            secondController.animateToItem(59, duration: const Duration(milliseconds: 300), curve: Curves.linear);
          } else {
            _stopTimer();
            _showFinishedDialog();
          }
        });
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() => _isRunning = false);
  }

  void _resetTimer() {
    _stopTimer();
    setState(() {
      selectedHour = initialHour;
      selectedMinute = initialMinute;
      selectedSecond = initialSecond;
      
      // Animate dials back to start
      hourController.animateToItem(selectedHour, duration: const Duration(milliseconds: 600), curve: Curves.decelerate);
      minuteController.animateToItem(selectedMinute, duration: const Duration(milliseconds: 600), curve: Curves.decelerate);
      secondController.animateToItem(selectedSecond, duration: const Duration(milliseconds: 600), curve: Curves.decelerate);
    });
  }

  bool get _hasMovedFromInitial {
    return selectedHour != initialHour || selectedMinute != initialMinute || selectedSecond != initialSecond;
  }

  // --- DIALOGS ---

  void _showAddPresetDialog() {
    final TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Timer'),
        content: TextField(controller: controller, decoration: const InputDecoration(hintText: 'Timer Name')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  frequentlyUsed.add({
                    'label': controller.text,
                    'duration': Duration(hours: selectedHour, minutes: selectedMinute, seconds: selectedSecond),
                  });
                });
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showFinishedDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Done!'),
        content: const Text('Your timer has finished.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    hourController.dispose();
    minuteController.dispose();
    secondController.dispose();
    super.dispose();
  }

  // --- BUILD UI ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F7FA),
      appBar: AppBar(
        title: const Text('Timer', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          // WHEELS
          Row(
            children: [
              _buildPicker(24, selectedHour, (v) => setState(() => selectedHour = v), hourController),
              _buildPicker(60, selectedMinute, (v) => setState(() => selectedMinute = v), minuteController),
              _buildPicker(60, selectedSecond, (v) => setState(() => selectedSecond = v), secondController),
            ],
          ),
          
          const SizedBox(height: 40),
          
          // PRESETS HEADER
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Frequently Used', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                IconButton(icon: const Icon(Icons.add_circle, color: Colors.blue), onPressed: _showAddPresetDialog),
              ],
            ),
          ),

          // PRESETS LIST
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: frequentlyUsed.length,
              itemBuilder: (context, index) {
                final item = frequentlyUsed[index];
                final dur = item['duration'] as Duration;
                return Dismissible(
                  key: UniqueKey(),
                  direction: DismissDirection.endToStart,
                  background: Container(color: Colors.red, alignment: Alignment.centerRight, padding: const EdgeInsets.only(right: 20), child: const Icon(Icons.delete, color: Colors.white)),
                  onDismissed: (_) => setState(() => frequentlyUsed.removeAt(index)),
                  child: Card(
                    child: ListTile(
                      title: Text(item['label']),
                      trailing: Text('${dur.inHours.toString().padLeft(2, '0')}:${(dur.inMinutes % 60).toString().padLeft(2, '0')}:${(dur.inSeconds % 60).toString().padLeft(2, '0')}'),
                      onTap: () {
                        _stopTimer();
                        setState(() {
                          selectedHour = dur.inHours;
                          selectedMinute = dur.inMinutes % 60;
                          selectedSecond = dur.inSeconds % 60;
                          initialHour = selectedHour;
                          initialMinute = selectedMinute;
                          initialSecond = selectedSecond;
                          hourController.jumpToItem(selectedHour);
                          minuteController.jumpToItem(selectedMinute);
                          secondController.jumpToItem(selectedSecond);
                        });
                      },
                    ),
                  ),
                );
              },
            ),
          ),

          // BUTTONS SECTION
          Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_isRunning && _hasMovedFromInitial)
                  Padding(
                    padding: const EdgeInsets.only(right: 24),
                    child: SizedBox(
                      width: 72,
                      height: 72,
                      child: FloatingActionButton.large(
                        heroTag: 'reset',
                        backgroundColor: Colors.white,
                        onPressed: _resetTimer,
                        child: const Icon(Icons.refresh, color: Colors.blue, size: 40),
                      ),
                    ),
                  ),
                SizedBox(
                  width: 72,
                  height: 72,
                  child: FloatingActionButton.large(
                    heroTag: 'play',
                    backgroundColor: _isRunning ? Colors.orange : Colors.blue,
                    onPressed: _toggleTimer,
                    child: Icon(_isRunning ? Icons.pause : Icons.play_arrow, size: 40),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPicker(int count, int selected, ValueChanged<int> onSelected, FixedExtentScrollController ctrl) {
    return Expanded(
      child: SizedBox(
        height: 180,
        child: ListWheelScrollView.useDelegate(
          controller: ctrl,
          itemExtent: 45,
          physics: _isRunning ? const NeverScrollableScrollPhysics() : const FixedExtentScrollPhysics(),
          onSelectedItemChanged: onSelected,
          childDelegate: ListWheelChildBuilderDelegate(
            builder: (context, index) {
              if (index < 0 || index >= count) return null;
              final isSelected = index == selected;
              return Center(
                child: Text(
                  index.toString().padLeft(2, '0'),
                  style: TextStyle(
                    fontSize: isSelected ? 32 : 20,
                    color: isSelected ? Colors.blue : Colors.black26,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              );
            },
            childCount: count,
          ),
        ),
      ),
    );
  }
}