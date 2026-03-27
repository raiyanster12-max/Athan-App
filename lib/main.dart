import 'package:flutter/material.dart';
import 'package:adhan/adhan.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:file_picker/file_picker.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const MaterialApp(
    // Pointing to our renamed class
    home: SimpleAthan(),
    debugShowCheckedModeBanner: false,
  ));
}

class SimpleAthan extends StatefulWidget {
  const SimpleAthan({super.key});

  @override
  State<SimpleAthan> createState() => _SimpleAthanState();
}

class _SimpleAthanState extends State<SimpleAthan> {
  PrayerTimes? _prayerTimes;
  final AudioPlayer _audioPlayer = AudioPlayer();
  String _statusMessage = "Initializing...";

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  // --- Logic Section (The "Modules" in VB terms) ---

  Future<void> _initializeApp() async {
    // 2026 standard for requesting Location, Notifications, and Audio files
    Map<Permission, PermissionStatus> statuses = await [
      Permission.location,
      Permission.notification,
      Permission.audio,
    ].request();

    if (statuses[Permission.location]!.isGranted) {
      _calculatePrayerTimes();
    } else {
      setState(() => _statusMessage = "Please grant location access.");
    }
  }

  Future<void> _calculatePrayerTimes() async {
    try {
      // Getting high-accuracy GPS coordinates
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      
      final coordinates = Coordinates(position.latitude, position.longitude);
      final params = CalculationMethod.muslim_world_league.getParameters();
      params.madhab = Madhab.hanafi;

      setState(() {
        _prayerTimes = PrayerTimes.today(coordinates, params);
        _statusMessage = "Times updated for your location";
      });
    } catch (e) {
      setState(() => _statusMessage = "Error: $e");
    }
  }

  Future<void> _pickAndPlayCustomAthan() async {
    // FilePicker handles the "OpenFileDialog" equivalent
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'mid'],
    );

    if (result != null && result.files.single.path != null) {
      // Play the selected file from the local path
      await _audioPlayer.play(DeviceFileSource(result.files.single.path!));
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Playing: ${result.files.single.name}")),
      );
    }
  }

  // --- UI Section (The Layout) ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A1A), // Clean dark background
      appBar: AppBar(
        title: const Text("Simple Athan"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_open),
            onPressed: _pickAndPlayCustomAthan,
            tooltip: "Select Custom Athan File",
          )
        ],
      ),
      body: _prayerTimes == null
          ? Center(child: Text(_statusMessage, style: const TextStyle(color: Colors.white)))
          : Column(
              children: [
                const SizedBox(height: 20),
                _buildPrayerTile("Fajr", _prayerTimes!.fajr),
                _buildPrayerTile("Dhuhr", _prayerTimes!.dhuhr),
                _buildPrayerTile("Asr", _prayerTimes!.asr),
                _buildPrayerTile("Maghrib", _prayerTimes!.maghrib),
                _buildPrayerTile("Isha", _prayerTimes!.isha),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Text(_statusMessage, 
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
                )
              ],
            ),
    );
  }

  Widget _buildPrayerTile(String name, DateTime time) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF2D2D2D),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, 
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500)),
          Text(DateFormat.jm().format(time), 
            style: const TextStyle(color: Colors.amberAccent, fontSize: 18, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}