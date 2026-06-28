import 'package:flutter/material.dart';
import 'dart:async';
import 'live_stream_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late ScrollController _scroll1;
  late ScrollController _scroll2;
  late ScrollController _logoScroll;
  late Timer _timer;

  static const Color surface = Colors.white;
  static const Color accent = Color(0xFFFF2727);
  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color textDark = Color(0xFF112C70);
  static const Color textLight = Color(0xFF5F728B);

  final List<Map<String, String>> _projects = [
    {
      "image": "assets/event_thumbnails/pmnc_2025.jpg",
      "title": "PMNC 2023 - PRACTICE SCRIMS",
      "prize": "\$100",
      "participants": "10,000",
      "viewers": "10k+",
    },
    {
      "image": "assets/event_thumbnails/clash_of_nations.jpg",
      "title": "PUBG MOBILE CLASH OF NATIONS",
      "prize": "€3000",
      "participants": "200",
      "viewers": "5k+",
    },
    {
      "image": "assets/event_thumbnails/pmhbs.jpg",
      "title": "PUBG MOBILE HILL BATTLEGROUND SERIES",
      "prize": "\$500",
      "participants": "220",
      "viewers": "70k+",
    },
    {
      "image": "assets/event_thumbnails/a1k1_cup.jpg",
      "title": "PUBG MOBILE K1 CUP",
      "prize": "\$500",
      "participants": "9,000",
      "viewers": "220k+",
    },
    {
      "image": "assets/event_thumbnails/mpclan.jpg",
      "title": "PUBG MOBILE TKL S6 LAN SERIES",
      "prize": "\$1000",
      "participants": "120",
      "viewers": "100k+",
    },
    {
      "image": "assets/event_thumbnails/mrssleague.jpg",
      "title": "MR MINI TOURNAMENT S1",
      "prize": "\$150",
      "participants": "128",
      "viewers": "50k+",
    },
    {
      "image": "assets/event_thumbnails/nill.jpg",
      "title": "SEVENS SUPER LEAGUE S2",
      "prize": "\$180",
      "participants": "64",
      "viewers": "50k+",
    },
    {
      "image": "assets/event_thumbnails/buro_challenge.jpg",
      "title": "PUBG MOBILE BURO CHALLENGE",
      "prize": "\$500",
      "participants": "400",
      "viewers": "50k+",
    },
  ];

  @override
  void initState() {
    super.initState();

    _scroll1 = ScrollController();
    _scroll2 = ScrollController();
    _logoScroll = ScrollController();

    _timer = Timer.periodic(
      const Duration(milliseconds: 16),
      (timer) {
        const speed = 0.5;

        if (_scroll1.hasClients) {
          final max = _scroll1.position.maxScrollExtent;
          final current = _scroll1.offset + speed;
          current >= max ? _scroll1.jumpTo(0) : _scroll1.jumpTo(current);
        }

        if (_scroll2.hasClients) {
          final max = _scroll2.position.maxScrollExtent;
          final current = _scroll2.offset - speed;
          current <= 0 ? _scroll2.jumpTo(max) : _scroll2.jumpTo(current);
        }

        if (_logoScroll.hasClients) {
          final max = _logoScroll.position.maxScrollExtent;
          final current = _logoScroll.offset + 0.7;
          current >= max ? _logoScroll.jumpTo(0) : _logoScroll.jumpTo(current);
        }
      },
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    _scroll1.dispose();
    _scroll2.dispose();
    _logoScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _introCard(),
          const SizedBox(height: 20),
          _watchButton(context),
          const SizedBox(height: 22),
          _sectionTitle("Services"),
          const SizedBox(height: 10),
          _serviceCard(
            Icons.emoji_events,
            "Esports Tournaments",
            "Tournament management and operations.",
          ),
          _serviceCard(
            Icons.live_tv,
            "Broadcast Production",
            "Professional live stream production.",
          ),
          _serviceCard(
            Icons.palette,
            "Graphics & Visuals",
            "Posters, overlays and media design.",
          ),
          const SizedBox(height: 20),
          _sectionTitle("A GLIMPSE OF OUR FEATURES"),
          const SizedBox(height: 10),
          SizedBox(
            height: 140,
            child: ListView(
              controller: _scroll1,
              scrollDirection: Axis.horizontal,
              children: [
                _loopRow([
                  "assets/features/api.jpg",
                  "assets/features/battlebar.jpg",
                  "assets/features/elimsalert.jpg",
                  "assets/features/footer.jpg",
                ]),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 140,
            child: ListView(
              controller: _scroll2,
              scrollDirection: Axis.horizontal,
              children: [
                _loopRow([
                  "assets/features/fraggers.jpg",
                  "assets/features/livestats.jpg",
                  "assets/features/observingplayer.jpg",
                  "assets/features/overallstandings.jpg",
                ]),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _sectionTitle("OUR PROJECTS"),
          const SizedBox(height: 10),
          GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.76,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _projects.length,
            itemBuilder: (context, index) {
              final project = _projects[index];

              return _projectCard(
                project["image"]!,
                project["title"]!,
                project["prize"]!,
                project["participants"]!,
                project["viewers"]!,
              );
            },
          ),
          const SizedBox(height: 22),
          _sectionTitle("CLIENTS & PARTNERS"),
          const SizedBox(height: 10),
          SizedBox(
            height: 90,
            child: ListView(
              controller: _logoScroll,
              scrollDirection: Axis.horizontal,
              children: [
                Row(
                  children: [
                    _logo("assets/clients/infinity_inc.png"),
                    _logo("assets/clients/rog_battleground.png"),
                    _logo("assets/clients/ingameesports.png"),
                    _logo("assets/clients/a1_esports.png"),
                    _logo("assets/clients/ashes_esports.png"),
                    _logo("assets/clients/cmf_esports.png"),
                    _logo("assets/clients/iesf.png"),
                    _logo("assets/clients/nb_esports.png"),
                    _logo("assets/clients/nrm_esports.png"),
                    _logo("assets/clients/zclub_esports.png"),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Widget _introCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF001A8D),
            Color(0xFF1145FF),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "GENERAL ESPORTS",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Change begins here.",
            style: TextStyle(
              color: accent,
              fontWeight: FontWeight.w800,
              fontSize: 14,
            ),
          ),
          SizedBox(height: 10),
          Text(
            "General Esports is a Bangladesh-based gaming media production company established in 2020. We specialize in esports tournaments, broadcasts, and media production solutions.",
            style: TextStyle(
              fontSize: 13.5,
              color: Colors.white70,
            ),
          ),
        ],
      ),
    );
  }

  static Widget _watchButton(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const LiveStreamPage(),
            ),
          );
        },
        icon: const Icon(Icons.live_tv),
        label: const Text(
          "Watch Live Stream",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  static Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w900,
        color: textDark,
      ),
    );
  }

  Widget _loopRow(List<String> images) {
    return Row(
      children: [
        ...images.map((img) => _animatedImage(img)),
        ...images.map((img) => _animatedImage(img)),
      ],
    );
  }

  Widget _animatedImage(String path) {
    return Container(
      margin: const EdgeInsets.only(right: 10),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: _imageBox(path),
      ),
    );
  }

  static Widget _imageBox(String path) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.asset(
        path,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade200,
            child: const Center(
              child: Icon(
                Icons.broken_image,
                color: Colors.grey,
              ),
            ),
          );
        },
      ),
    );
  }

  static Widget _projectCard(
    String image,
    String title,
    String prizePool,
    String participants,
    String viewers,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Image.asset(
              image,
              width: double.infinity,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: Colors.grey.shade200,
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.grey,
                    ),
                  ),
                );
              },
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 7, 8, 7),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 32,
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF0F2C59),
                        height: 1.15,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _miniStat("Prize", prizePool, Colors.red),
                      _divider(),
                      _miniStat("Players", participants, textLight),
                      _divider(),
                      _miniStat("Views", viewers, Colors.red),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _miniStat(String label, String value, Color labelColor) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 7.2,
              color: labelColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
              color: Color(0xFF0F2C59),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _divider() {
    return Container(
      width: 1,
      height: 22,
      margin: const EdgeInsets.symmetric(horizontal: 4),
      color: const Color(0xFFE2E8F0),
    );
  }

  static Widget _logo(String path) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(10),
      color: surface,
      child: SizedBox(
        width: 110,
        child: Image.asset(
          path,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) {
            return const Center(
              child: Icon(
                Icons.business,
                color: Colors.grey,
                size: 35,
              ),
            );
          },
        ),
      ),
    );
  }

  static Widget _serviceCard(
    IconData icon,
    String title,
    String subtitle,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            color: primaryBlue,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: textDark,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: textLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}