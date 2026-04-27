import 'dart:async';
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() => runApp(MaterialApp(
      theme: ThemeData.dark(),
      home: BasketballScoreboard(),
      debugShowCheckedModeBanner: false,
    ));

class BasketballScoreboard extends StatefulWidget {
  @override
  _BasketballScoreboardState createState() => _BasketballScoreboardState();
}

class _BasketballScoreboardState extends State<BasketballScoreboard> {
  int _studentScore = 0;
  int _teacherScore = 0;
  int _secondsRemaining = 1200; 
  int _totalSeconds = 1200;
  bool _isRunning = false;
  bool _isInitialized = false; 
  Timer? _timer;

  String _studentName = "";
  String _teacherName = "";
  final TextEditingController _studentController = TextEditingController();
  final TextEditingController _teacherController = TextEditingController();
  final TextEditingController _timeController = TextEditingController(text: "20");

  @override
  void initState() {
    super.initState();
    _loadData();
    _studentController.addListener(() => setState(() {}));
    _teacherController.addListener(() => setState(() {}));
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _studentName = prefs.getString('studentName') ?? "";
      _teacherName = prefs.getString('teacherName') ?? "Teacher";
      _studentController.text = _studentName;
      _teacherController.text = _teacherName;
      if (_studentName.isNotEmpty) _isInitialized = true;
    });
  }

  void _toggleTimer() {
    if (_isRunning) {
      _timer?.cancel();
    } else {
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          if (_secondsRemaining > 0) {
            _secondsRemaining--;
          } else {
            _timer?.cancel();
            _isRunning = false;
          }
        });
      });
    }
    setState(() => _isRunning = !_isRunning);
  }

  void _resetGame() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _secondsRemaining = _totalSeconds;
      _studentScore = 0;
      _teacherScore = 0;
    });
  }

  int get _currentQuarter {
    if (_secondsRemaining <= 0) return 4;
    double progress = (_totalSeconds - _secondsRemaining) / _totalSeconds;
    if (progress < 0.25) return 1;
    if (progress < 0.50) return 2;
    if (progress < 0.75) return 3;
    return 4;
  }

  String _formatTime(int seconds) {
    int mins = seconds ~/ 60;
    int secs = seconds % 60;
    return "${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isSmallMobile = screenWidth < 400;

    String displayStudent = _isInitialized ? _studentName : _studentController.text;
    String displayTeacher = _isInitialized ? _teacherName : _teacherController.text;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          child: Container(
            width: 500, 
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 10),
                
                // TITLE WITH AUTO-SHRINK
                SizedBox(
                  width: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: const Text(
                      "Phonogram Basketball",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 38, 
                        fontWeight: FontWeight.bold,
                        color: Colors.white, 
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                ),

                // VS LINE WITH AUTO-SHRINK
                if (displayStudent.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          "$displayStudent vs. $displayTeacher",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 26, 
                            fontWeight: FontWeight.w600,
                            color: Colors.blueAccent, 
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                  ),
                const SizedBox(height: 20),

                // CLOCK CONTAINER
                Container(
                  width: isSmallMobile ? 280 : 320,
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white, width: 3),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _formatTime(_secondsRemaining),
                    style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 75,
                      color: Colors.yellowAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(height: 25),

                // SCORES ROW
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildPlayerColumn(
                      displayStudent.isEmpty ? "STUDENT" : displayStudent.toUpperCase(), 
                      _studentScore, 
                      () => setState(() => _studentScore += 2),
                      "+2 Student",
                      isSmallMobile
                    ),
                    _buildQuarterColumn(isSmallMobile),
                    _buildPlayerColumn(
                      displayTeacher.isEmpty ? "TEACHER" : displayTeacher.toUpperCase(), 
                      _teacherScore, 
                      () => setState(() => _teacherScore += 2),
                      "+2 Teacher",
                      isSmallMobile
                    ),
                  ],
                ),
                const SizedBox(height: 30),

                if (!_isInitialized) 
                  _buildSetupFields()
                else
                  _buildTimerControls(),

                const SizedBox(height: 30),
                _buildFooter(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayerColumn(String label, int score, VoidCallback onAdd, String btnLabel, bool isSmall) {
    return SizedBox(
      width: isSmall ? 140 : 160,
      child: Column(
        children: [
          Text(label, 
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1),
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Container(
            width: isSmall ? 120 : 135,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white24, width: 2),
              color: Colors.black,
            ),
            child: Text(
              score.toString().padLeft(2, '0'),
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 55, 
                color: Colors.redAccent,
                fontWeight: FontWeight.bold
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: isSmall ? 120 : 135,
            child: ElevatedButton(
              onPressed: onAdd,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueGrey[800],
                padding: const EdgeInsets.symmetric(vertical: 10),
              ),
              child: Text(btnLabel, style: const TextStyle(fontSize: 13)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuarterColumn(bool isSmall) {
    return Column(
      children: [
        const Text("PERIOD", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)), 
        const SizedBox(height: 8),
        Container(
          width: 75, 
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(border: Border.all(color: Colors.white24)),
          child: Text(
            _currentQuarter.toString(),
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 30, 
              color: Colors.greenAccent,
              fontWeight: FontWeight.bold
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimerControls() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton(
              icon: Icon(_isRunning ? Icons.pause_circle_filled : Icons.play_circle_filled, 
              size: 45, color: _isRunning ? Colors.yellow : Colors.green), 
              onPressed: _toggleTimer
            ),
            const SizedBox(width: 15),
            IconButton(
              icon: const Icon(Icons.refresh, size: 45, color: Colors.red), 
              onPressed: _resetGame
            ),
          ],
        ),
        TextButton(
          onPressed: () => setState(() => _isInitialized = false), 
          child: const Text("Reset Session / Change Names", style: TextStyle(color: Colors.grey, fontSize: 13))
        ),
      ],
    );
  }

  Widget _buildSetupFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Setup Game", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(controller: _teacherController, decoration: const InputDecoration(labelText: "Teacher Name", isDense: true)),
        TextField(controller: _studentController, decoration: const InputDecoration(labelText: "Student Name", isDense: true)),
        TextField(controller: _timeController, decoration: const InputDecoration(labelText: "Session Minutes", isDense: true)),
        const SizedBox(height: 15),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('studentName', _studentController.text);
              await prefs.setString('teacherName', _teacherController.text);
              setState(() {
                _studentName = _studentController.text;
                _teacherName = _teacherController.text;
                _totalSeconds = (int.tryParse(_timeController.text) ?? 20) * 60;
                _secondsRemaining = _totalSeconds;
                _isInitialized = true;
              });
            },
            child: const Text("Initialize Scoreboard"),
          ),
        )
      ],
    );
  }

  Widget _buildFooter() {
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        const Text("Brought to you by ", style: TextStyle(fontSize: 11, color: Colors.grey)),
        InkWell(
          onTap: () => html.window.open('https://www.phonogramuniversity.com', '_blank'),
          child: const Text(
            "Phonogram University",
            style: TextStyle(fontSize: 11, color: Colors.blue, decoration: TextDecoration.underline),
          ),
        ),
      ],
    );
  }
}