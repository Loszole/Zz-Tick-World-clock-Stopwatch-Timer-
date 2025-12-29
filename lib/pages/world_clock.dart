
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import 'package:geolocator/geolocator.dart';
import 'dart:async';
import 'add_city.dart';


class WorldClockPage extends StatefulWidget {
	const WorldClockPage({super.key});

	@override
	State<WorldClockPage> createState() => _WorldClockPageState();
}

class _WorldClockPageState extends State<WorldClockPage> {
			Timer? _timer;
		List<Map<String, dynamic>> cities = [];

	String? currentLocation;
	DateTime? deviceTime;

	@override
	void initState() {
		super.initState();
		_getDeviceTime();
		_getLocation();
		// Update the clock every second
		_timer = Timer.periodic(const Duration(seconds: 1), (timer) {
			if (mounted) {
				setState(() {
					deviceTime = DateTime.now();
				});
			}
		});
	}
	
	@override
	void dispose() {
		_timer?.cancel();
		super.dispose();
	}

	Future<void> _getDeviceTime() async {
		setState(() {
			deviceTime = DateTime.now();
		});
	}

	Future<void> _getLocation() async {
		try {
			bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
			if (!serviceEnabled) {
				currentLocation = 'Unknown';
				setState(() {});
				return;
			}
			LocationPermission permission = await Geolocator.checkPermission();
			if (permission == LocationPermission.denied) {
				permission = await Geolocator.requestPermission();
				if (permission == LocationPermission.denied) {
					currentLocation = 'Unknown';
					setState(() {});
					return;
				}
			}
			if (permission == LocationPermission.deniedForever) {
				currentLocation = 'Unknown';
				setState(() {});
				return;
			}
			Position position = await Geolocator.getCurrentPosition();
			currentLocation = 'Lat: ${position.latitude.toStringAsFixed(2)}, Long: ${position.longitude.toStringAsFixed(2)}';
			setState(() {});
		} catch (e) {
			currentLocation = 'Unknown';
			setState(() {});
		}
	}

	DateTime getCityTime(Duration offset) {
	return DateTime.now().toUtc().add(offset); // Correct: UTC + city offset
	}

	@override
	Widget build(BuildContext context) {
		return Scaffold(
			backgroundColor: const Color(0xFFF7F7FA),
			appBar: AppBar(
				backgroundColor: Colors.transparent,
				elevation: 0,
				actions: [
					IconButton(
						icon: const Icon(Icons.more_vert, color: Colors.black54),
						onPressed: () {},
					),
				],
				automaticallyImplyLeading: false,
			),
			body: Column(
				children: [
					const SizedBox(height: 8),
					// Analog clock
					Center(
						child: SizedBox(
							width: 220,
							height: 220,
							child: CustomPaint(
								painter: _AnalogClockPainter(DateTime.now()),
							),
						),
					),
					const SizedBox(height: 12),
					Text(
						(currentLocation != null ? 'Location: $currentLocation | ' : '') +
								DateFormat('EEE, d MMM').format(deviceTime ?? DateTime.now()),
						style: const TextStyle(color: Colors.black54, fontSize: 15),
					),
					const SizedBox(height: 16),
					Expanded(
						child: ListView.builder(
							padding: const EdgeInsets.symmetric(horizontal: 16),
							itemCount: cities.length,
							itemBuilder: (context, index) {
								final city = cities[index];
								final time = getCityTime(city['offset']);
								return Padding(
									padding: const EdgeInsets.only(bottom: 16),
									child: Material(
										borderRadius: BorderRadius.circular(16),
										elevation: 1,
										color: Colors.white,
										child: ListTile(
											title: Text(city['name'], style: const TextStyle(fontWeight: FontWeight.bold)),
											subtitle: Text(city['desc']),
											trailing: Column(
												mainAxisAlignment: MainAxisAlignment.center,
												crossAxisAlignment: CrossAxisAlignment.end,
												children: [
													Text(
														DateFormat('h:mm').format(time),
														style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
													),
													const SizedBox(height: 2),
													Text(
														DateFormat('a').format(time),
														style: const TextStyle(fontSize: 12, color: Colors.black54),
													),
												],
											),
										),
									),
								);
							},
						),
					),
				],
			),
			floatingActionButton: FloatingActionButton(
				onPressed: () async {
					final currentNames = cities.map((c) => c['name'] as String).toSet();
					final result = await Navigator.push(
						context,
						MaterialPageRoute(
							builder: (context) => AddCityPage(initiallyChecked: currentNames),
						),
					);
					if (result != null && result is List) {
						setState(() {
							cities = [
								for (final city in result)
									{
										'name': city['name'],
										'offset': city['offset'],
										'desc': city['gmt'] ?? '',
									}
							];
						});
					}
				},
				backgroundColor: Colors.blue,
				child: const Icon(Icons.add, size: 32),
			),
			floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
		);
	}
}


class _AnalogClockPainter extends CustomPainter {
	final DateTime dateTime;
	_AnalogClockPainter(this.dateTime);

	@override
	void paint(Canvas canvas, Size size) {
		final center = Offset(size.width / 2, size.height / 2);
		final radius = size.width / 2 - 8;
		final paintCircle = Paint()
			..color = Colors.white
			..style = PaintingStyle.fill
			..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);
		final paintBorder = Paint()
			..color = Colors.black12
			..style = PaintingStyle.stroke
			..strokeWidth = 2;

		// Draw clock face
		canvas.drawCircle(center, radius, paintCircle);
		canvas.drawCircle(center, radius, paintBorder);

		// Draw hour marks
		final markPaint = Paint()
			..color = Colors.black26
			..strokeWidth = 2;
		for (int i = 0; i < 12; i++) {
			final angle = (i * 30) * math.pi / 180;
			final p1 = Offset(center.dx + (radius - 8) * math.sin(angle), center.dy - (radius - 8) * math.cos(angle));
			final p2 = Offset(center.dx + radius * math.sin(angle), center.dy - radius * math.cos(angle));
			canvas.drawLine(p1, p2, markPaint);
		}

		// Draw hands
		final hour = dateTime.hour % 12;
		final minute = dateTime.minute;
		final second = dateTime.second;

		final hourAngle = ((hour + minute / 60) * 30) * math.pi / 180;
		final minAngle = (minute * 6) * math.pi / 180;
		final secAngle = (second * 6) * math.pi / 180;

		final hourHand = Paint()
			..color = Colors.black
			..strokeWidth = 8
			..strokeCap = StrokeCap.round;
		final minHand = Paint()
			..color = Colors.black
			..strokeWidth = 5
			..strokeCap = StrokeCap.round;
		final secHand = Paint()
			..color = Colors.blue
			..strokeWidth = 2
			..strokeCap = StrokeCap.round;

		canvas.drawLine(center, Offset(center.dx + (radius - 60) * math.sin(hourAngle), center.dy - (radius - 60) * math.cos(hourAngle)), hourHand);
		canvas.drawLine(center, Offset(center.dx + (radius - 30) * math.sin(minAngle), center.dy - (radius - 30) * math.cos(minAngle)), minHand);
		canvas.drawLine(center, Offset(center.dx + (radius - 20) * math.sin(secAngle), center.dy - (radius - 20) * math.cos(secAngle)), secHand);
	}

	@override
	bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// Helper for math functions
class Math {
	static double sin(double deg) => math.sin(_toRadians(deg));
	static double cos(double deg) => math.cos(_toRadians(deg));
	static double _toRadians(double deg) => deg * math.pi / 180;
}
