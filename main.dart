
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const GoalBeepApp());
}

const Color bg = Color(0xFF07111F);
const Color panel = Color(0xFF101E2D);
const Color green = Color(0xFF42E38A);
const Color muted = Color(0xFF91A2B5);

const String apiBase =
    'https://goalbeep-api.mehmetaligazel10.workers.dev';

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

class Match {
  final String league;
  final String country;
  final String home;
  final String away;
  final String homeLogo;
  final String awayLogo;
  final int homeGoals;
  final int awayGoals;
  final int? minute;
  final String status;

  const Match({
    required this.league,
    required this.country,
    required this.home,
    required this.away,
    required this.homeLogo,
    required this.awayLogo,
    required this.homeGoals,
    required this.awayGoals,
    required this.minute,
    required this.status,
  });

  factory Match.fromJson(Map<String, dynamic> json) {
    final fixture = Map<String, dynamic>.from(
      json['fixture'] ?? {},
    );
    final league = Map<String, dynamic>.from(
      json['league'] ?? {},
    );
    final teams = Map<String, dynamic>.from(
      json['teams'] ?? {},
    );
    final home = Map<String, dynamic>.from(
      teams['home'] ?? {},
    );
    final away = Map<String, dynamic>.from(
      teams['away'] ?? {},
    );
    final goals = Map<String, dynamic>.from(
      json['goals'] ?? {},
    );
    final status = Map<String, dynamic>.from(
      fixture['status'] ?? {},
    );

    return Match(
      league: league['name']?.toString() ?? 'Bilinmeyen lig',
      country: league['country']?.toString() ?? '',
      home: home['name']?.toString() ?? 'Ev sahibi',
      away: away['name']?.toString() ?? 'Deplasman',
      homeLogo: home['logo']?.toString() ?? '',
      awayLogo: away['logo']?.toString() ?? '',
      homeGoals: (goals['home'] as num?)?.toInt() ?? 0,
      awayGoals: (goals['away'] as num?)?.toInt() ?? 0,
      minute: (status['elapsed'] as num?)?.toInt(),
      status: status['long']?.toString() ??
          status['short']?.toString() ?? '',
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

  bool loading = false;
  String? error;
  List<Match> matches = [];

  Timer? refreshTimer;

  final sports = const [
    ('Futbol', Icons.sports_soccer),
    ('Basketbol', Icons.sports_basketball),
    ('Tenis', Icons.sports_tennis),
    ('Voleybol', Icons.sports_volleyball),
    ('Hentbol', Icons.sports_handball),
    ('Motor sporları', Icons.sports_motorsports),
  ];

  @override
  void initState() {
    super.initState();
    loadMatches();

    refreshTimer = Timer.periodic(
      const Duration(seconds: 60),
      (_) => loadMatches(),
    );
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> loadMatches() async {
    if (loading) return;

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final response = await http
          .get(Uri.parse('$apiBase/live'))
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200) {
        throw Exception('Sunucu hatası: ${response.statusCode}');
      }

      final data = jsonDecode(response.body);

      if (data is! Map<String, dynamic>) {
        throw Exception('Geçersiz sunucu yanıtı');
      }

      final apiErrors = data['errors'];

      if (apiErrors is Map && apiErrors.isNotEmpty) {
        throw Exception('Canlı maç servisi hata bildirdi');
      }

      if (apiErrors is List && apiErrors.isNotEmpty) {
        throw Exception('Canlı maç servisi hata bildirdi');
      }

      final List items = data['response'] ?? [];

      final loaded = items.map((item) {
        return Match.fromJson(
          Map<String, dynamic>.from(item),
        );
      }).toList();

      if (!mounted) return;

      setState(() {
        matches = loaded;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            header(),
            sportSelector(),
            Expanded(
              child: RefreshIndicator(
                color: green,
                onRefresh: loadMatches,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
                  children: [
                    Row(
                      children: [
                        const Text(
                          'CANLI MAÇLAR',
                          style: TextStyle(
                            color: muted,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          onPressed: loading ? null : loadMatches,
                          icon: const Icon(
                            Icons.refresh,
                            color: green,
                          ),
                        ),
                      ],
                    ),

                    if (sportIndex != 0)
                      emptyMessage(
                        'Bu spor dalının canlı verileri henüz bağlanmadı.',
                        Icons.sports,
                      )
                    else if (loading && matches.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(35),
                        child: Center(
                          child: CircularProgressIndicator(
                            color: green,
                          ),
                        ),
                      )
                    else if (error != null && matches.isEmpty)
                      emptyMessage(
                        'Maç verileri alınamadı.\n$error',
                        Icons.wifi_off,
                      )
                    else if (matches.isEmpty)
                      emptyMessage(
                        'Şu anda canlı maç bulunmuyor.',
                        Icons.sports_score,
                      )
                    else
                      ...matches.map(matchCard),

                    const SizedBox(height: 20),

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
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF0B1725),
        indicatorColor: green.withOpacity(.16),
        selectedIndex: navIndex,
        onDestinationSelected: (i) {
          setState(() => navIndex = i);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Ana sayfa',
          ),
          NavigationDestination(
            icon: Icon(Icons.star_border),
            label: 'Favoriler',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            label: 'Takvim',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget header() {
    return Padding(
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
            child: const Icon(
              Icons.sports_score,
              color: bg,
            ),
          ),
          const SizedBox(width: 10),
          const Text(
            'Goal',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text(
            'Beep',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: green,
            ),
          ),
          const Spacer(),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'BUILD 007',
                style: TextStyle(
                  color: green,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'v1.0.1',
                style: TextStyle(
                  color: muted,
                  fontSize: 9,
                ),
              ),
            ],
          ),
          const SizedBox(width: 5),
          IconButton(
            onPressed: loadMatches,
            icon: const Icon(Icons.refresh),
          ),
          const Icon(Icons.notifications_none),
        ],
      ),
    );
  }

  Widget sportSelector() {
    return SizedBox(
      height: 84,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: sports.length,
        separatorBuilder: (_, __) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final selected = sportIndex == i;

          return GestureDetector(
            onTap: () {
              setState(() => sportIndex = i);
            },
            child: Container(
              width: 82,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: selected ? green.withOpacity(.13) : panel,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: selected
                      ? green.withOpacity(.65)
                      : Colors.white10,
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    sports[i].$2,
                    color: selected ? green : muted,
                    size: 23,
                  ),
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
    );
  }

  Widget matchCard(Match match) {
    return Container(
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
              Expanded(
                child: Text(
                  '${match.country} • ${match.league}',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ),
              Text(
                match.minute != null
                    ? "${match.minute}'"
                    : match.status,
                style: const TextStyle(
                  color: green,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 5),
              const Icon(Icons.circle, color: green, size: 7),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: team(match.home, match.homeLogo),
              ),
              Column(
                children: [
                  Text(
                    '${match.homeGoals} - ${match.awayGoals}',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const Text(
                    'CANLI',
                    style: TextStyle(
                      color: green,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Expanded(
                child: team(
                  match.away,
                  match.awayLogo,
                  right: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget team(
    String name,
    String logo, {
    bool right = false,
  }) {
    return Column(
      crossAxisAlignment: right
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (logo.isNotEmpty)
          Image.network(
            logo,
            width: 30,
            height: 30,
            errorBuilder: (_, __, ___) {
              return const Icon(
                Icons.shield,
                color: muted,
                size: 30,
              );
            },
          )
        else
          const Icon(
            Icons.shield,
            color: muted,
            size: 30,
          ),
        const SizedBox(height: 7),
        Text(
          name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: right ? TextAlign.end : TextAlign.start,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget emptyMessage(String message, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 45,
        horizontal: 20,
      ),
      child: Column(
        children: [
          Icon(icon, color: muted, size: 42),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: muted,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 15),
          if (error != null)
            TextButton(
              onPressed: loadMatches,
              child: const Text('Tekrar dene'),
            ),
        ],
      ),
    );
  }
}
