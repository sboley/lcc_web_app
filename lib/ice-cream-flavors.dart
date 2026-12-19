import 'dart:math';
import 'package:flutter/material.dart';
import 'seasonal_notice.dart';
import 'services/menu_api.dart';

class FlavorScreen extends StatefulWidget {
  const FlavorScreen({Key? key}) : super(key: key);

  @override
  State<FlavorScreen> createState() => _FlavorScreenState();
}


class _FlavorScreenState extends State<FlavorScreen> {
  late Future<MenuData> _flavorData;

  static const List<String> defaultHours = [
    "Closed for the Season",
    // "Monday- 2-8pm",
    // "Tuesday- 2-8pm",
    // "Wednesday- 2-8pm",
    // "Thursday- 2-8pm",
    // "Friday- 12-9pm",
    // "Saturday- 12-9pm",
    // "Sunday- 12-8pm",
  ];

  static const List<String> defaultFlavors = [
    "Be back in Mid-March",
    // "Brown Sugar Cheesecake",
    // "Cotton Candy Crunch",
    // "Coffee",
    // "Ube & Beyond",
    // "Maker's Mark Butter Pecan",
    // "Italian Coconut Cake",
    // "*Dairy Free: Strawberry Sorbet",
    // "* Every Day Flavors",
    // "Cookie Dough",
    // "Buckeye",
    // "Chocolate",
    // "Birthday Cake",
    // "Dulce De Leche",
    // "Peanut Butter Cup",
    // "Strawberry",
    // "Butter Pecan",
    // "Cookie Monster",
    // "Blue Moon",
    // "Mint Freckle",
    // "Vanilla",
    // "Salty Caramel",
    // "Cookies-n-creme",
    // "# Limited-Time Sundaes",
    // "N/A",
  ];

  @override
  void initState() {
    super.initState();
    if (!isSeasonallyClosed) {
      _refresh();
    }
  }

  void _refresh() {
    setState(() {
      _flavorData = MenuApi().getMenu();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🍨 Lake City Creamery'),
        backgroundColor: Colors.pink[100],
        actions: isSeasonallyClosed ? null : [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
            onPressed: _refresh,
          ),
        ],
      ),
      body: isSeasonallyClosed
          ? SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Align(
                alignment: Alignment.topCenter,
                child: _buildCard(
                  width: 500,
                  child: const SeasonalNotice(),
                ),
              ),
            )
          : FutureBuilder<MenuData>(
        future: _flavorData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final menu = snapshot.data;
          final flavors = (menu != null && menu.flavors.isNotEmpty)
              ? menu.flavors
              : defaultFlavors;
          final hours = (menu != null && menu.hours.isNotEmpty)
              ? menu.hours
              : defaultHours;

          final today = DateTime.now();
          final seed = int.parse('${today.year}${today.month}${today.day}');
          final daily = flavors[Random(seed).nextInt(flavors.length)];

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Align(
              alignment: Alignment.topCenter,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Daily flavor card
                  _buildCard(
                    width: 500, // max width
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, color: Colors.pink, size: 36),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Today's Flavor: $daily",
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.pink,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Hours card
                  _buildCard(
                    width: 500, // max width
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Center(
                                child: Icon(
                                  Icons.schedule,
                                  color: Colors.pink,
                                  size: 36,
                                ),
                              ),
                              Center(child: SizedBox(width: 12)),
                              Center(
                                child: Text(
                                  "Hours",
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        ...hours.map(
                              (h) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.0),
                            child: Text(
                              h,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Flavors list
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        "Current Flavors:",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: flavors.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (context, index) {
                      final flavor = flavors[index];
                      final isDaily = flavor == daily;

                      return Card(
                        color: isDaily ? Colors.pink[100] : Colors.white,
                        child: ListTile(
                          leading: const Icon(
                            Icons.icecream,
                            color: Colors.brown,
                          ),
                          title: Text(flavor),
                          trailing: isDaily
                              ? const Icon(
                            Icons.check_circle,
                            color: Colors.pink,
                          )
                              : null,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard({required Widget child, double? width}) {
    return Container(
      width: width ?? double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.pink[50], // card background color
        borderRadius: BorderRadius.circular(20), // rounded corners
        boxShadow: const [
          BoxShadow(
            color: Colors.black45, // shadow color
            blurRadius: 6, // how blurry the shadow is
            offset: Offset(0, 3), // shadow position: horizontal, vertical
          ),
        ],
      ),
      child: child,
    );
  }
}