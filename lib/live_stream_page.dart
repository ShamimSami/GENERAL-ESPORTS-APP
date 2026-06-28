import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class LiveStreamPage extends StatefulWidget {
  final String gameName;
  final String videoUrl;
  final bool isTournament;
  final String? tournamentId;

  const LiveStreamPage({
    super.key,
    this.gameName = "Valorant",
    this.videoUrl = "",
    this.isTournament = false,
    this.tournamentId,
  });

  @override
  State<LiveStreamPage> createState() => _LiveStreamPageState();
}

class _LiveStreamPageState extends State<LiveStreamPage> {
  late YoutubePlayerController controller;

  static const Color bg = Color(0xFFF4F7FC);
  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color accentRed = Color(0xFFFF2727);
  static const Color textDark = Color(0xFF0F172A);
  static const Color textLight = Color(0xFF64748B);

  final List<Map<String, String>> games = const [
    {
      "title": "Free Fire",
      "image": "assets/Game_icons/freefire.jpg",
      "url": "https://www.youtube.com/watch?v=SQklZaM5KGA",
    },
    {
      "title": "PUBG Mobile",
      "image": "assets/Game_icons/pubg.jpg",
      "url": "https://www.youtube.com/watch?v=dla6rgVZ9zk",
    },
    {
      "title": "Mobile Legends",
      "image": "assets/Game_icons/mobile_legends.png",
      "url": "https://www.youtube.com/watch?v=bj4xspZwQhk",
    },
    {
      "title": "FC Mobile",
      "image": "assets/Game_icons/fc_mobile.png",
      "url": "https://www.youtube.com/watch?v=16Eqf3rkxZc",
    },
    {
      "title": "Valorant",
      "image": "assets/Game_icons/Valorant_Logo.png",
      "url": "https://www.youtube.com/watch?v=MXvyAVsnqTc",
    },
    {
      "title": "Call Of Duty Mobile",
      "image": "assets/Game_icons/Call_of_duty.jpeg",
      "url": "https://www.youtube.com/watch?v=6dRAq9_yjbQ",
    },
  ];

  String selectedGameName = "";
  String selectedVideoUrl = "";

  @override
  void initState() {
    super.initState();

    final initialGame = getInitialGame();

    selectedGameName = initialGame["title"] ?? "Valorant";
    selectedVideoUrl = initialGame["url"] ?? "";

    final videoId = YoutubePlayer.convertUrlToId(selectedVideoUrl) ??
        YoutubePlayer.convertUrlToId(widget.videoUrl) ??
        "MXvyAVsnqTc";

    controller = YoutubePlayerController(
      initialVideoId: videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
        isLive: false,
        forceHD: false,
        enableCaption: false,
      ),
    );
  }

  Map<String, String> getInitialGame() {
    final inputGame = widget.gameName.toLowerCase().trim();

    for (final game in games) {
      final title = game["title"]!.toLowerCase().trim();

      if (title == inputGame ||
          title.contains(inputGame) ||
          inputGame.contains(title)) {
        return game;
      }
    }

    if (widget.videoUrl.trim().isNotEmpty) {
      return {
        "title": widget.gameName,
        "image": "",
        "url": widget.videoUrl,
      };
    }

    return games.firstWhere(
      (game) => game["title"] == "Valorant",
      orElse: () => games.first,
    );
  }

  void loadVideo({
    required String title,
    required String url,
  }) {
    final videoId = YoutubePlayer.convertUrlToId(url);

    if (videoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: accentRed,
          content: Text("Invalid YouTube video link"),
        ),
      );
      return;
    }

    setState(() {
      selectedGameName = title;
      selectedVideoUrl = url;
    });

    controller.load(videoId);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Widget gameCard({
    required String title,
    required String image,
    required String url,
  }) {
    final bool selected = selectedGameName == title;

    return Container(
      width: 180,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: selected ? accentRed : Colors.transparent,
          width: selected ? 2 : 0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              loadVideo(title: title, url: url);
            },
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              child: Image.asset(
                image,
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Container(
                    height: 120,
                    width: double.infinity,
                    color: const Color(0xFFE2E8F0),
                    child: const Icon(
                      Icons.sports_esports,
                      color: textLight,
                      size: 34,
                    ),
                  );
                },
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  height: 42,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      loadVideo(title: title, url: url);
                    },
                    icon: const Icon(Icons.play_arrow),
                    label: const Text(
                      "WATCH",
                      style: TextStyle(fontWeight: FontWeight.w900),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentRed,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _liveBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: accentRed,
        borderRadius: BorderRadius.circular(30),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.circle,
            color: Colors.white,
            size: 12,
          ),
          SizedBox(width: 8),
          Text(
            "LIVE NOW",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  Widget _gameList() {
    return SizedBox(
      height: 250,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: games.length,
        itemBuilder: (context, index) {
          final game = games[index];

          return gameCard(
            title: game["title"]!,
            image: game["image"]!,
            url: game["url"]!,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return YoutubePlayerBuilder(
      player: YoutubePlayer(
        controller: controller,
        showVideoProgressIndicator: true,
        progressIndicatorColor: accentRed,
      ),
      builder: (context, player) {
        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            title: Text(
              selectedGameName,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
            centerTitle: true,
            backgroundColor: Colors.white,
            foregroundColor: primaryBlue,
            elevation: 0,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _liveBadge(),
                const SizedBox(height: 20),
                Text(
                  "$selectedGameName Live Stream",
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Watch esports tournaments live directly from the app.",
                  style: TextStyle(
                    color: textLight,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 25),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: player,
                  ),
                ),
                const SizedBox(height: 30),
                const Text(
                  "Select Game",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: textDark,
                  ),
                ),
                const SizedBox(height: 20),
                _gameList(),
              ],
            ),
          ),
        );
      },
    );
  }
}