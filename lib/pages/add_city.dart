
import 'package:flutter/material.dart';

// Example city data. In a real app, use a comprehensive city/timezone list.
const List<Map<String, dynamic>> worldCities = [
	{'name': 'Abidjan', 'offset': Duration(hours: 0), 'gmt': 'GMT+00:00'},
	{'name': 'Abu Dhabi', 'offset': Duration(hours: 4), 'gmt': 'GMT+04:00'},
	{'name': 'Abuja', 'offset': Duration(hours: 1), 'gmt': 'GMT+01:00'},
	{'name': 'Accra', 'offset': Duration(hours: 0), 'gmt': 'GMT+00:00'},
	{'name': 'Adak', 'offset': Duration(hours: -10), 'gmt': 'GMT-10:00'},
	{'name': 'Adamstown', 'offset': Duration(hours: -8), 'gmt': 'GMT-08:00'},
	{'name': 'Addis Ababa', 'offset': Duration(hours: 3), 'gmt': 'GMT+03:00'},
	{'name': 'Adelaide', 'offset': Duration(hours: 10, minutes: 30), 'gmt': 'GMT+10:30'},
	{'name': 'Aden', 'offset': Duration(hours: 3), 'gmt': 'GMT+03:00'},
	// ... add more cities as needed ...
];


class AddCityPage extends StatefulWidget {
	final Set<String> initiallyChecked;
	const AddCityPage({super.key, this.initiallyChecked = const {}});

	@override
	State<AddCityPage> createState() => _AddCityPageState();
}

class _AddCityPageState extends State<AddCityPage> {
	String search = '';
	// Track checked cities by name
	late Set<String> checkedCities;

	@override
	void initState() {
		super.initState();
		checkedCities = Set<String>.from(widget.initiallyChecked);
	}

	@override
	Widget build(BuildContext context) {
		final filtered = worldCities
				.where((city) => city['name'].toLowerCase().contains(search.toLowerCase()))
				.toList();

		return Scaffold(
			appBar: AppBar(
				backgroundColor: Colors.white,
				elevation: 0,
				leading: TextButton(
					onPressed: () => Navigator.of(context).pop(),
					child: const Text('Cancel', style: TextStyle(color: Colors.blue, fontSize: 16)),
				),
				title: const Text('Add city', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
				centerTitle: true,
				actions: [
					TextButton(
						onPressed: () {
							// Return all checked cities as a list
							final selected = worldCities.where((city) => checkedCities.contains(city['name'])).toList();
							Navigator.of(context).pop(selected);
						},
						child: const Text('Done', style: TextStyle(color: Colors.blue, fontSize: 16)),
					),
				],
			),
			backgroundColor: const Color(0xFFF7F7FA),
			body: Column(
				children: [
					Padding(
						padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
						child: TextField(
							decoration: InputDecoration(
								hintText: 'City, country, or region',
								prefixIcon: const Icon(Icons.search),
								filled: true,
								fillColor: Colors.white,
								contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
								border: OutlineInputBorder(
									borderRadius: BorderRadius.circular(16),
									borderSide: BorderSide.none,
								),
							),
							onChanged: (value) => setState(() => search = value),
						),
					),
					Expanded(
						child: ListView.separated(
							itemCount: filtered.length,
							separatorBuilder: (context, i) => const Divider(height: 1, color: Color(0xFFE0E0E0)),
							itemBuilder: (context, index) {
								final city = filtered[index];
								final cityName = city['name'] as String;
								final isChecked = checkedCities.contains(cityName);
								return CheckboxListTile(
									key: ValueKey(cityName),
									value: isChecked,
									onChanged: (bool? checked) {
										setState(() {
											if (checked == true) {
												checkedCities.add(cityName);
											} else {
												checkedCities.remove(cityName);
											}
										});
									},
									title: Text(cityName, style: const TextStyle(fontWeight: FontWeight.bold)),
									subtitle: Text(city['gmt'], style: const TextStyle(color: Colors.black54)),
									controlAffinity: ListTileControlAffinity.leading,
									dense: true,
								);
							},
						),
					),
				],
			),
		);
	}
}
