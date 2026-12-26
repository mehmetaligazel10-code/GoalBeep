
import 'package:flutter/material.dart';

void main() => runApp(const GoalBeepApp());

const bg = Color(0xFF07111F);
const panel = Color(0xFF101E2D);
const green = Color(0xFF42E38A);
const muted = Color(0xFF91A2B5);

class GoalBeepApp extends StatelessWidget {
  const GoalBeepApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GoalBeep',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int sportIndex = 0;
  int navIndex = 0;

  final sports = const [
    ('Futbol', Icons.sports_soccer),
    ('Basketbol', Icons.sports_basketball),
    ('Tenis', Icons.sports_tennis),
    ('Voleybol', Icons.sports_volleyball),
    ('Hentbol', Icons.sports_handball),
    ('Motor sporları', Icons.sports_motorsports),
  ];

  final matches = const [
    ('Süper Lig', 'Beşiktaş', 'Galatasaray', '20:00'),
    ('Premier League', 'Arsenal', 'Liverpool', '22:00'),
    ('La Liga', 'Real Madrid', 'Barcelona', '22:30'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 18),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: green,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.sports_score, color: bg),
                  ),
                  const SizedBox(width: 10),
                  const Text('Goal',
                      style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
                  const Text('Beep',
                      style: TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: green)),
                  const Spacer(),
                  IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
                  IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_none)),
                ],
              ),
            ),
            SizedBox(
              height: 84,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: sports.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final selected = sportIndex == i;
                  return GestureDetector(
                    onTap: () => setState(() => sportIndex = i),
                    child: Container(
                      width: 82,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: selected ? green.withOpacity(.13) : panel,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: selected ? green.withOpacity(.65) : Colors.white10,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(sports[i].$2, color: selected ? green : muted, size: 23),
                          const SizedBox(height: 6),
                          Text(
                            sports[i].$1,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: selected ? Colors.white : muted,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                children: [
                  const Text(
                    'ÖNE ÇIKAN MAÇLAR',
                    style: TextStyle(
                      color: muted,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...matches.map((m) => Container(
                        margin: const EdgeInsets.only(bottom: 11),
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: panel,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: Colors.white10),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Text(m.$1, style: const TextStyle(color: muted, fontSize: 11)),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: green.withOpacity(.12),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'Yakında',
                                    style: TextStyle(color: green, fontSize: 10, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(m.$2, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                ),
                                Column(
                                  children: [
                                    Text(m.$4, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                                    const Text('VS', style: TextStyle(color: muted, fontSize: 9)),
                                  ],
                                ),
                                Expanded(
                                  child: Text(m.$3, textAlign: TextAlign.end, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: panel,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.bolt, color: green, size: 28),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Favori takımlarını takip et, maç bildirimlerini kaçırma.',
                            style: TextStyle(fontSize: 13),
                          ),
                        ),
                        Icon(Icons.chevron_right, color: muted),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0B1725),
        indicatorColor: green.withOpacity(.16),
        selectedIndex: navIndex,
        onDestinationSelected: (i) => setState(() => navIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Ana sayfa'),
          NavigationDestination(icon: Icon(Icons.star_border), label: 'Favoriler'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Takvim'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}
