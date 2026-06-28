import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'cart_manager.dart';

class PackagePage extends StatefulWidget {
  const PackagePage({super.key});

  @override
  State<PackagePage> createState() => _PackagePageState();
}

class _PackagePageState extends State<PackagePage> {
  final supabase = Supabase.instance.client;

  // Global Design Tokens Matching Your Light Theme Theme Summary
  static const Color bgIceGray = Color(0xFFF3F6FA);
  static const Color cardWhite = Color(0xFFFFFFFF);
  static const Color primaryBlue = Color(0xFF0034E6);
  static const Color navyBlue = Color(0xFF001B7A);
  static const Color accentRed = Color(0xFFFF2727);
  static const Color darkCrimson = Color(0xFFB80000);
  static const Color textDeepIndigo = Color(0xFF112C70);
  static const Color textSlateGray = Color(0xFF5F728B);
  static const Color successGreen = Color(0xFF4CAF50);

  // Specific Game Design Accent Tones
  static const Color colorValorant = Color(0xFFFF4655);
  static const Color colorPubg = Color(0xFFF2A900);
  static const Color colorFreeFire = Color(0xFFFF6A00);
  static const Color colorCod = Color(0xFF1F1F1F);
  static const Color colorMlbb = Color(0xFF00C5FF);
  static const Color colorFifa = Color(0xFF00BE44);
  static const Color colorGenshin = Color(0xFFE2C393);
  static const Color colorSoloLeveling = Color(0xFF6314AF);

  // Navigation / Switcher Filter States
  int _selectedMainTabIndex = 0; // 0 = Subscriptions, 1 = Game Top Up
  int _selectedSubCategoryIndex = 0;
  String? _selectedTopUpGameId;

  // Dynamic Selection Performance State Tracking
  Map<String, dynamic>? _selectedPackageData;
  int _purchaseQuantity = 1;
  bool _isCheckingOut = false;

  final TextEditingController _quantityController =
      TextEditingController(text: "1");

  // Broadcaster Packages Categories Array
  final List<String> subscriptionCategories = [
    "Tournament Management",
    "PUBG Broadcast",
    "Free Fire Broadcast",
    "Valorant Broadcast",
    "Call Of Duty Broadcast",
    "Mobile Legend Package",
  ];

  // Broadcast Service Packages Dataset Structural Matrix
  final Map<String, List<Map<String, dynamic>>> broadcastPackagesData = {
    "Tournament Management": [
      {
        "id": "tm_starter",
        "title": "Starter Tournament Pass",
        "priceRaw": 3000,
        "price": "৳3,000",
        "isPerMatch": false,
        "badgeText": "STARTER",
        "badgeColor": primaryBlue,
        "isPopular": false,
        "description":
            "Access to 3 amateur tournaments, custom profile badge, and basic entry tier perks.",
        "features": [
          "3 Tournament Entries",
          "Basic Profile Badge",
          "Standard Support"
        ]
      },
      {
        "id": "tm_pro",
        "title": "Pro Competitor Bundle",
        "priceRaw": 5500,
        "price": "৳5,500",
        "isPerMatch": false,
        "badgeText": "BEST VALUE",
        "badgeColor": accentRed,
        "isPopular": true,
        "description":
            "Unlock premium elite tier bracket matching, advanced live stat tracking dashboards, and prime entries.",
        "features": [
          "Unlimited Tournament Entries",
          "Elite Stat Dashboard",
          "Priority Matchmaking",
          "Premium Support"
        ]
      }
    ],
    "PUBG Broadcast": [
      {
        "id": "pubg_gold",
        "title": "GOLD BROADCAST PACKAGE",
        "priceRaw": 899,
        "price": "৳899 / MATCH",
        "isPerMatch": true,
        "badgeText": "Basic",
        "badgeColor": colorPubg,
        "isPopular": false,
        "description":
            "Streamlined live data ecosystem covering critical match feeds, custom map streams, and default player stats.",
        "features": [
          "Preview / Trailer Production Engine",
          "Event Structure (Format, Prize pool, Point table)",
          "Participant Data (Playing Teams / Rosters)",
          "Game Feed Access (API integration)",
          "Map Feed (Team level visualization)",
          "Real-Time Stats with Ranking updates",
          "Real-Time Elimination & Fragging Alerts",
          "WWCD Team Stats & Match Summary",
          "Overall Standings & Top Fragging Analytics"
        ]
      },
      {
        "id": "pubg_plat",
        "title": "PLATINUM BROADCAST PACKAGE",
        "priceRaw": 1399,
        "price": "৳1,399 / MATCH",
        "isPerMatch": true,
        "badgeText": "ULTIMATE PRODUCTION",
        "badgeColor": accentRed,
        "isPopular": true,
        "description":
            "Unlocks ultimate broadcast depth including custom layouts, player imagery, multi-POV configurations, and head-to-head metrics.",
        "features": [
          "Preview / Trailer Production Engine",
          "Participant Data (Teams + In-Depth Rosters)",
          "Game Feed Access (Advanced Dedicated API)",
          "Multi POV Production Feeds Support",
          "Real-Time Stats with Matrix Rankings",
          "Observing Player's Real-Time Photo Stream",
          "Real-Time Elimination & Fragging Alerts",
          "Map Wise Detailed Team Stats Breakdown",
          "Highlights (Replays, Final Blows)",
          "WWCD Team Stats & Match Summary Matrix",
          "Top Fraggers & Head to Head Stats"
        ]
      }
    ],
    "Free Fire Broadcast": [
      {
        "id": "ff_gold",
        "title": "BOOYAH GOLD SYSTEM",
        "priceRaw": 799,
        "price": "৳799 / MATCH",
        "isPerMatch": true,
        "badgeText": "POPULAR",
        "badgeColor": colorFreeFire,
        "isPopular": false,
        "description":
            "Standardized broadcast tool featuring safe layout engines and map overlays optimized for mobile workflows.",
        "features": [
          "Event Structure Parsing",
          "Live Leaderboards",
          "Player Default Stat Overlays",
          "Booyah Analytics Summary"
        ]
      },
      {
        "id": "ff_plat",
        "title": "BOOYAH PLATINUM ECLIPSE",
        "priceRaw": 1250,
        "price": "৳1,250 / MATCH",
        "isPerMatch": true,
        "badgeText": "PRO PRODUCTION",
        "badgeColor": accentRed,
        "isPopular": true,
        "description":
            "Full eSports production tier bringing personalized survivor telemetry, custom animations, and hyper-reactive battle bars.",
        "features": [
          "Multi POV Feed Controller",
          "Custom Photo Overlays",
          "Advanced Heatmaps & Zone Tracking",
          "Head-to-Head Comparison Arrays"
        ]
      }
    ],
    "Valorant Broadcast": [
      {
        "id": "val_gold",
        "title": "SPIKE GOLD ARRAY",
        "priceRaw": 999,
        "price": "৳999 / MATCH",
        "isPerMatch": true,
        "badgeText": "COMPETITIVE",
        "badgeColor": colorValorant,
        "isPopular": false,
        "description":
            "Essential desktop casting overlays tracking objective data, player rosters, and economic statistics.",
        "features": [
          "Economy Tracking Feed",
          "Roster & Agent Selection Layouts",
          "Clutch Scenario Analytics",
          "Default Stats Engine"
        ]
      },
      {
        "id": "val_plat",
        "title": "RADIANITE PLATINUM OVERLORD",
        "priceRaw": 1499,
        "price": "৳1,499 / MATCH",
        "isPerMatch": true,
        "badgeText": "ELITE CASTING",
        "badgeColor": accentRed,
        "isPopular": true,
        "description":
            "The ultimate tactical toolset rendering agent specific setups, real-time defuse status, and cinematic instant replay matrices.",
        "features": [
          "API Game Feed Integration",
          "Custom Agent Headshots Display",
          "Real-Time Ability Economy Bars",
          "Head-to-Head Player Performance Duel Matrix"
        ]
      }
    ],
    "Call Of Duty Broadcast": [
      {
        "id": "cod_gold",
        "title": "STRIKE HORIZON GRID",
        "priceRaw": 1100,
        "price": "৳1,100 / MATCH",
        "isPerMatch": true,
        "badgeText": "TACTICAL",
        "badgeColor": colorCod,
        "isPopular": false,
        "description":
            "Optimized multiplayer/warzone layout arrays with loadout configuration triggers and killstreak overlays.",
        "features": [
          "Loadout Tracker Integration",
          "Killstreak Queue Analytics",
          "Scoreboard Feed Overlays",
          "Basic Minimap Vectors"
        ]
      },
      {
        "id": "cod_plat",
        "title": "VANGUARD PRESTIGE OVERLORD",
        "priceRaw": 1650,
        "price": "৳1,650 / MATCH",
        "isPerMatch": true,
        "badgeText": "PRO PRODUCTION",
        "badgeColor": accentRed,
        "isPopular": true,
        "description":
            "Premium casting system offering multi-angle cinematic cams, interactive heatmaps, and micro-second weapon analytics.",
        "features": [
          "Cinematic Killcam Feeds",
          "Real-Time Weapon Stat Matrix",
          "Squad Status Telemetry Bars",
          "Advanced Multi-POV Dashboard"
        ]
      }
    ],
    "Mobile Legend Package": [
      {
        "id": "mlbb_gold",
        "title": "DAWN HORIZON RUNES",
        "priceRaw": 850,
        "price": "৳850 / MATCH",
        "isPerMatch": true,
        "badgeText": "COMPETITIVE",
        "badgeColor": colorMlbb,
        "isPopular": false,
        "description":
            "Standard design assets optimized for arena matchups tracking gold differences, team composition, and turtle respawns.",
        "features": [
          "Net Worth Dynamic Graph",
          "Draft Pick Lane Visualization",
          "Objective Control Indicators",
          "KDA Live Matrix Engine"
        ]
      },
      {
        "id": "mlbb_plat",
        "title": "MYTHIC ECLIPSE PRO M5",
        "priceRaw": 1350,
        "price": "৳1,350 / MATCH",
        "isPerMatch": true,
        "badgeText": "CHAMPIONSHIP",
        "badgeColor": accentRed,
        "isPopular": true,
        "description":
            "Elite production setup running lightning reactive stat triggers, skill cool-down matrices, and automated MVP analytics.",
        "features": [
          "Skill Cooldown Telemetry Array",
          "Lord/Turtle Live Health Bars",
          "Automated Teamfight Analytics",
          "Player Growth & Itemization Curve"
        ]
      }
    ]
  };

  // Game Top-Up Currencies Dataset with Graphics Path Links
  final List<Map<String, dynamic>> gamesTopUpData = [
  {
    "id": "game_pubg",
    "name": "PUBG Mobile",
    "imagePath": "assets/Game_icons/pubg.jpg",
    "color": colorPubg,
    "currencyName": "UC",
    "packages": [
      {
        "id": "pubg_60uc",
        "title": "60 UC Pack",
        "priceRaw": 95,
        "price": "৳95",
        "isPerMatch": false,
        "description": "Global direct UID ecosystem loading drop.",
        "features": ["Only Character ID Required", "5 Min Delivery"],
        "isPopular": false
      },
      {
        "id": "pubg_325uc",
        "title": "325 UC Bundle",
        "priceRaw": 460,
        "price": "৳460",
        "isPerMatch": false,
        "description": "Royale Pass tier unlock access premium tier.",
        "features": ["Includes Bonus 25 UC", "In-Game Mail Verification"],
        "isPopular": true
      }
    ]
  },
  {
    "id": "game_freefire",
    "name": "Free Fire",
    "imagePath": "assets/Game_icons/freefire.jpg",
    "color": colorFreeFire,
    "currencyName": "Diamonds",
    "packages": [
      {
        "id": "ff_115d",
        "title": "115 Diamonds Pack",
        "priceRaw": 85,
        "price": "৳85",
        "isPerMatch": false,
        "description": "Garena Player ID direct loading ecosystem.",
        "features": ["Player ID Topup Only", "5-Min Processing Speed"],
        "isPopular": false
      },
      {
        "id": "ff_610d",
        "title": "610 Diamonds Combo",
        "priceRaw": 440,
        "price": "৳440",
        "isPerMatch": false,
        "description": "Weekly Subscription Plus Direct Core Diamonds Combo.",
        "features": ["Free Elite Badge Booster", "Instant Verification Dispatch"],
        "isPopular": true
      }
    ]
  },
  {
    "id": "game_valorant",
    "name": "Valorant",
    "imagePath": "assets/Game_icons/Valorant_Logo.png",
    "color": colorValorant,
    "currencyName": "VP",
    "packages": [
      {
        "id": "val_475vp",
        "title": "475 VP",
        "priceRaw": 480,
        "price": "৳480",
        "isPerMatch": false,
        "description": "Riot Games Region Locked (BR/Asia Pin Setup).",
        "features": ["Instant Digital Code", "Zero Account Access Required"],
        "isPopular": false
      }
    ]
  },
  {
    "id": "game_cod",
    "name": "Call of Duty",
    "imagePath": "assets/Game_icons/Call_of_duty.jpeg",
    "color": colorCod,
    "currencyName": "CP Points",
    "packages": [
      {
        "id": "cod_80cp",
        "title": "80 CP Pack",
        "priceRaw": 110,
        "price": "৳110",
        "isPerMatch": false,
        "description": "Direct Player ID delivery for Battle Pass progression.",
        "features": ["UID Verification Only", "Instant Automated Drop"],
        "isPopular": false
      },
      {
        "id": "cod_420cp",
        "title": "420 CP Vault",
        "priceRaw": 550,
        "price": "৳550",
        "isPerMatch": false,
        "description": "Premium crate unlocks and standard tier weapon crates.",
        "features": ["Includes Bonus CP", "Safe Login Secured Delivery"],
        "isPopular": true
      }
    ]
  },
  {
    "id": "game_fifa",
    "name": "FIFA Mobile",
    "imagePath": "assets/Game_icons/fifa_2026.png",
    "color": colorFifa,
    "currencyName": "FC Points",
    "packages": [
      {
        "id": "fifa_100fc",
        "title": "100 FC Points",
        "priceRaw": 130,
        "price": "৳130",
        "isPerMatch": false,
        "description": "Unlock immediate player packs and basic setup assets.",
        "features": ["User Code Input Only", "Fast Dispatch Action"],
        "isPopular": false
      }
    ]
  },
  {
    "id": "game_efootball",
    "name": "eFootball",
    "imagePath": "assets/Game_icons/efootball.png",
    "color": primaryBlue,
    "currencyName": "Coins",
    "packages": [
      {
        "id": "efb_130c",
        "title": "130 eFootball Coins",
        "priceRaw": 140,
        "price": "৳140",
        "isPerMatch": false,
        "description": "Konami account ID distribution array setup.",
        "features": ["Konami ID Required", "Safe Account Injection"],
        "isPopular": false
      }
    ]
  },
  {
    "id": "game_mlbb",
    "name": "Mobile Legends",
    "imagePath": "assets/Game_icons/mobile_legends.png",
    "color": colorMlbb,
    "currencyName": "Diamonds",
    "packages": [
      {
        "id": "mlbb_86d",
        "title": "86 Diamonds Pack",
        "priceRaw": 115,
        "price": "৳115",
        "isPerMatch": false,
        "description": "Moonton User ID and Zone ID automated server drops.",
        "features": ["User ID + Zone ID Input", "Instant Delivery Setup"],
        "isPopular": false
      }
    ]
  },
  {
    "id": "game_genshin",
    "name": "Genshin Impact",
    "imagePath": "assets/Game_icons/gunshin_impact.webp",
    "color": colorGenshin,
    "currencyName": "Crystals",
    "packages": [
      {
        "id": "genshin_60c",
        "title": "60 Genesis Crystals",
        "priceRaw": 120,
        "price": "৳120",
        "isPerMatch": false,
        "description": "Hoyoverse Account UID direct server region setup matching.",
        "features": ["UID + Server Select", "10 Min Secure Load"],
        "isPopular": false
      }
    ]
  },
  {
    "id": "game_sololeveling",
    "name": "Solo Leveling",
    "imagePath": "assets/Game_icons/solo_leveling.webp",
    "color": colorSoloLeveling,
    "currencyName": "Stones",
    "packages": [
      {
        "id": "solo_250s",
        "title": "250 Essence Stones",
        "priceRaw": 290,
        "price": "৳290",
        "isPerMatch": false,
        "description": "Netmarble linked identifier automated platform sync drop.",
        "features": ["Player ID Injection", "24/7 Automated Delivery"],
        "isPopular": false
      }
    ]
  }
];

  @override
  void initState() {
    super.initState();
    _selectInitialDefaultPackage();
  }

  void _selectInitialDefaultPackage() {
    final currentCategoryName =
        subscriptionCategories[_selectedSubCategoryIndex];
    if (broadcastPackagesData[currentCategoryName] != null &&
        broadcastPackagesData[currentCategoryName]!.isNotEmpty) {
      _selectedPackageData = broadcastPackagesData[currentCategoryName]![0];
    }
  }

  List<BoxShadow> get _softShadow => [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 16,
          offset: const Offset(0, 6),
        )
      ];

  /// Appends the actively selected item config parameters to CartManager system
  void handleAddItemToCart() {
    if (_selectedPackageData == null) return;

    if (_purchaseQuantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter a valid quantity package amount.")),
      );
      return;
    }

    String? gameId;
    String? gameName;

    if (_selectedMainTabIndex == 1 && _selectedTopUpGameId != null) {
      final game =
          gamesTopUpData.firstWhere((g) => g["id"] == _selectedTopUpGameId);
      gameId = game["id"].toString();
      gameName = game["name"].toString();
    }

    CartManager.instance.addToCart(
      package: _selectedPackageData!,
      quantity: _purchaseQuantity,
      categoryContext: _selectedMainTabIndex == 0 ? "subscription" : "topup",
      gameId: gameId,
      gameName: gameName,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: successGreen,
        behavior: SnackBarBehavior.floating,
        content: Text(
            "Added to Cart • ${_selectedPackageData!['title']} ($_purchaseQuantity Items)"),
        action: SnackBarAction(
          label: "VIEW CART",
          textColor: Colors.white,
          onPressed: _openCartTrayBottomSheet,
        ),
      ),
    );
  }

  /// Bulk pushes cart list item layers straight into Supabase backend server table
  Future<void> executeCartCheckout() async {
    final cartItems = CartManager.instance.items;
    if (cartItems.isEmpty) return;

    final user = supabase.auth.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first to submit orders.")),
      );
      return;
    }

    setState(() {
      _isCheckingOut = true;
    });

    try {
      // Map entire cart structure into list array payloads matching columns schema
      final List<Map<String, dynamic>> multiOrderPayload =
          cartItems.map((item) {
        return {
          "user_id": user.id,
          "package_name": item.title,
          "matches": item.quantity,
          "total": item.priceRaw * item.quantity,
          "category_context": item.categoryContext
        };
      }).toList();

      await supabase.from("packages").insert(multiOrderPayload);

      // Cleanse cached local memory states upon success
      CartManager.instance.clearCart();
      if (mounted) Navigator.pop(context); // Close sheet tray

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          content: Text("All items in cart successfully ordered!"),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            backgroundColor: accentRed,
            content: Text("Order failed: ${e.toString()}")),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isCheckingOut = false;
        });
      }
    }
  }

  /// Opens the cart sheet overlay
  void _openCartTrayBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return ValueListenableBuilder<List<CartItem>>(
              valueListenable: CartManager.instance.cartNotifier,
              builder: (context, currentCart, child) {
                return Container(
                  // Wrap maxHeight inside standard BoxConstraints
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * 0.85,
                  ),
                  decoration: const BoxDecoration(
                    color: bgIceGray,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(32)),
                  ),
                  child: Column(
                    // ... rest of your code remains exactly the same
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Handle Accent Line
                      Center(
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 14),
                          width: 48,
                          height: 5,
                          decoration: BoxDecoration(
                            color: const Color(0xFFCBD5E1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "MY SHOPPING CART (${currentCart.length})",
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: textDeepIndigo),
                            ),
                            if (currentCart.isNotEmpty)
                              TextButton(
                                onPressed: () {
                                  CartManager.instance.clearCart();
                                  setModalState(() {});
                                },
                                child: const Text("Clear All",
                                    style: TextStyle(
                                        color: accentRed,
                                        fontWeight: FontWeight.bold)),
                              )
                          ],
                        ),
                      ),
                      const Divider(color: Color(0xFFE2E8F0)),
                      if (currentCart.isEmpty)
                        const Expanded(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 60.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.shopping_bag_outlined,
                                      size: 64, color: textSlateGray),
                                  SizedBox(height: 12),
                                  Text("Your cart is currently empty",
                                      style: TextStyle(
                                          color: textSlateGray,
                                          fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                        )
                      else ...[
                        Flexible(
                          child: ListView.builder(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 20, vertical: 10),
                            itemCount: currentCart.length,
                            itemBuilder: (context, idx) {
                              final item = currentCart[idx];
                              final int itemTotal =
                                  item.priceRaw * item.quantity;
                              return Container(
                                margin: const EdgeInsets.only(bottom: 14),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: cardWhite,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: _softShadow,
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w900,
                                                fontSize: 15,
                                                color: textDeepIndigo),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.gameName != null
                                                ? "${item.gameName} • ${item.priceDisplay}"
                                                : item.priceDisplay,
                                            style: const TextStyle(
                                                color: textSlateGray,
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            "৳$itemTotal",
                                            style: const TextStyle(
                                                color: darkCrimson,
                                                fontWeight: FontWeight.w900,
                                                fontSize: 16),
                                          )
                                        ],
                                      ),
                                    ),
                                    // Quantity Selector Mechanics Row
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () {
                                            CartManager.instance
                                                .decrementQuantity(item.id);
                                            setModalState(() {});
                                          },
                                          icon: const Icon(
                                              Icons.remove_circle_outline,
                                              color: textSlateGray),
                                        ),
                                        Text(
                                          "${item.quantity}",
                                          style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w900,
                                              color: textDeepIndigo),
                                        ),
                                        IconButton(
                                          onPressed: () {
                                            CartManager.instance
                                                .incrementQuantity(item.id);
                                            setModalState(() {});
                                          },
                                          icon: const Icon(
                                              Icons.add_circle_outline,
                                              color: primaryBlue),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        // Total Checkout Container Footer
                        Container(
                          padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
                          decoration: BoxDecoration(
                            color: cardWhite,
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 20,
                                  offset: const Offset(0, -4))
                            ],
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(24)),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text("GRAND TOTAL:",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w900,
                                          fontSize: 15,
                                          color: textSlateGray)),
                                  Text(
                                    "৳${CartManager.instance.totalCartPrice}",
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 26,
                                        color: darkCrimson),
                                  )
                                ],
                              ),
                              const SizedBox(height: 16),
                              SizedBox(
                                width: double.infinity,
                                height: 54,
                                child: ElevatedButton(
                                  onPressed: _isCheckingOut
                                      ? null
                                      : () => executeCartCheckout(),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryBlue,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(16)),
                                  ),
                                  child: _isCheckingOut
                                      ? const SizedBox(
                                          width: 24,
                                          height: 24,
                                          child: CircularProgressIndicator(
                                              color: Colors.white,
                                              strokeWidth: 2.5))
                                      : const Text("PROCEED TO CHECKOUT",
                                          style: TextStyle(
                                              fontWeight: FontWeight.w900,
                                              fontSize: 16)),
                                ),
                              )
                            ],
                          ),
                        )
                      ]
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgIceGray,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPremiumHeaderBanner(),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _selectedMainTabIndex == 0
                        ? _buildBroadcastSubscriptionsSegment()
                        : _buildGameTopUpSegment(),
                    if (_selectedPackageData != null) ...[
                      const SizedBox(height: 24),
                      _buildDynamicQuantityInputCalculator(),
                      const SizedBox(height: 24),
                      _buildResponsiveTotalSummaryDisplay(),
                      const SizedBox(height: 24),
                      _buildDynamicActionPurchaseButton(),
                    ],
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumHeaderBanner() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [navyBlue, primaryBlue],
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              const Center(
                child: Text(
                  "STORE",
                  style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.5),
                ),
              ),
              // Floating Cart Icon Layer with Live Count Badge
              Positioned(
                right: 0,
                child: GestureDetector(
                  onTap: _openCartTrayBottomSheet,
                  child: ValueListenableBuilder<List<CartItem>>(
                    valueListenable: CartManager.instance.cartNotifier,
                    builder: (context, items, child) {
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          const Icon(Icons.shopping_bag_outlined,
                              color: Colors.white, size: 28),
                          if (items.isNotEmpty)
                            Positioned(
                              right: -4,
                              top: -4,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                    color: accentRed, shape: BoxShape.circle),
                                constraints: const BoxConstraints(
                                    minWidth: 16, minHeight: 16),
                                child: Text(
                                  "${items.length}",
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            )
                        ],
                      );
                    },
                  ),
                ),
              )
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(50),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _buildNavigationButton(
                    title: "Subscriptions",
                    isActive: _selectedMainTabIndex == 0,
                    onTap: () => setState(() {
                      _selectedMainTabIndex = 0;
                      _selectedSubCategoryIndex = 0;
                      _selectedTopUpGameId = null;
                      _purchaseQuantity = 1;
                      _quantityController.text = "1";
                      _selectInitialDefaultPackage();
                    }),
                  ),
                ),
                Expanded(
                  child: _buildNavigationButton(
                    title: "Game Top Up",
                    isActive: _selectedMainTabIndex == 1,
                    onTap: () => setState(() {
                      _selectedMainTabIndex = 1;
                      _selectedTopUpGameId = null;
                      _selectedPackageData = null;
                      _purchaseQuantity = 1;
                      _quantityController.text = "1";
                    }),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButton(
      {required String title,
      required bool isActive,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: isActive ? cardWhite : Colors.transparent,
          borderRadius: BorderRadius.circular(50),
        ),
        child: Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w900,
            color: isActive ? textDeepIndigo : Colors.white70,
          ),
        ),
      ),
    );
  }

  Widget _buildBroadcastSubscriptionsSegment() {
    final currentCategoryName =
        subscriptionCategories[_selectedSubCategoryIndex];
    final currentPackages = broadcastPackagesData[currentCategoryName] ?? [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(
              subscriptionCategories.length,
              (index) {
                final bool isCategoryActive =
                    _selectedSubCategoryIndex == index;
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(subscriptionCategories[index]),
                    selected: isCategoryActive,
                    selectedColor: textDeepIndigo,
                    backgroundColor: cardWhite,
                    labelStyle: TextStyle(
                      color: isCategoryActive ? cardWhite : textSlateGray,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(50)),
                    side: BorderSide(
                        color: isCategoryActive
                            ? textDeepIndigo
                            : const Color(0xFFE2E8F0)),
                    showCheckmark: false,
                    elevation: isCategoryActive ? 2 : 0,
                    onSelected: (bool selected) {
                      if (selected) {
                        setState(() {
                          _selectedSubCategoryIndex = index;
                          final nextCategory = subscriptionCategories[index];
                          if (broadcastPackagesData[nextCategory] != null &&
                              broadcastPackagesData[nextCategory]!.isNotEmpty) {
                            _selectedPackageData =
                                broadcastPackagesData[nextCategory]![0];
                          } else {
                            _selectedPackageData = null;
                          }
                        });
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          "AVAILABLE PACKAGES",
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w900, color: textDeepIndigo),
        ),
        const SizedBox(height: 14),
        if (currentPackages.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text("No packages available for this category.",
                style: TextStyle(color: textSlateGray)),
          )
        else
          ...currentPackages
              .map((package) => _buildModularPackageCard(package)),
      ],
    );
  }

  Widget _buildGameTopUpSegment() {
    if (_selectedTopUpGameId != null) {
      final selectedGameData =
          gamesTopUpData.firstWhere((g) => g["id"] == _selectedTopUpGameId);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextButton.icon(
            onPressed: () => setState(() {
              _selectedTopUpGameId = null;
              _selectedPackageData = null;
            }),
            icon: const Icon(Icons.arrow_back_ios_new,
                color: primaryBlue, size: 14),
            label: const Text("Back to Games",
                style: TextStyle(
                    color: primaryBlue,
                    fontWeight: FontWeight.w900,
                    fontSize: 14)),
          ),
          const SizedBox(height: 12),
          Text(
            "${selectedGameData['name'].toString().toUpperCase()} TOPUP PACKS",
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: textDeepIndigo),
          ),
          const SizedBox(height: 14),
          ...(selectedGameData["packages"] as List<Map<String, dynamic>>).map(
            (package) => _buildModularPackageCard(package,
                gameColor: selectedGameData["color"]),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "SELECT GAME FOR TOPUP",
          style: TextStyle(
              fontSize: 18, fontWeight: FontWeight.w900, color: textDeepIndigo),
        ),
        const SizedBox(height: 16),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: gamesTopUpData.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2, // Production look: 2-column wide layout
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            childAspectRatio: 0.80,
          ),
          itemBuilder: (context, index) {
            final targetGame = gamesTopUpData[index];
            final bool isGameCardSelected =
                _selectedTopUpGameId == targetGame["id"];

            return InkWell(
              onTap: () => setState(() {
                _selectedTopUpGameId = targetGame["id"];
                _selectedPackageData = (targetGame["packages"] as List)[0];
              }),
              borderRadius: BorderRadius.circular(20),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: cardWhite,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: _softShadow,
                  border: Border.all(
                    color: isGameCardSelected
                        ? accentRed
                        : const Color(0xFFE2E8F0),
                    width: isGameCardSelected ? 2.5 : 1.0,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 13,
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(18)),
                        child: Image.asset(
                          targetGame["imagePath"],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: bgIceGray,
                              alignment: Alignment.center,
                              child: const Icon(Icons.sports_esports,
                                  color: textSlateGray, size: 28),
                            );
                          },
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 6,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12.0, vertical: 4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              targetGame["name"],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: textDeepIndigo),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              targetGame["currencyName"],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: textSlateGray),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        )
      ],
    );
  }

  Widget _buildModularPackageCard(Map<String, dynamic> package,
      {Color? gameColor}) {
    final bool isPopular = package["isPopular"] ?? false;
    final String labelBadgeText = package["badgeText"] ?? "POPULAR";
    final bool isSelected = _selectedPackageData?["id"] == package["id"];

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPackageData = package;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          color: cardWhite,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isSelected ? accentRed : const Color(0xFFE2E8F0),
            width: isSelected ? 2.5 : 1,
          ),
          boxShadow: _softShadow,
        ),
        child: Stack(
          children: [
            if (isPopular || package["badgeText"] != null)
              Positioned(
                top: 0,
                right: 24,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected ? accentRed : const Color(0xFF94A3B8),
                    borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(12)),
                  ),
                  child: Text(
                    labelBadgeText.toUpperCase(),
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: bgIceGray,
                        child: Icon(Icons.military_tech,
                            color: isSelected ? accentRed : textSlateGray,
                            size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              package["title"],
                              style: const TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: textDeepIndigo),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              package["price"],
                              style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.w900,
                                  color: isSelected
                                      ? darkCrimson
                                      : textDeepIndigo),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    package["description"],
                    style: const TextStyle(
                        fontSize: 13, color: textSlateGray, height: 1.5),
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    height: 1,
                    color: const Color(0xFFE2E8F0),
                  ),
                  ...List.generate(
                    (package["features"] as List).length,
                    (index) => Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(top: 2.0),
                            child: Icon(Icons.check_circle_outline,
                                size: 16, color: successGreen),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              package["features"][index],
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: textDeepIndigo),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDynamicQuantityInputCalculator() {
    bool isMatchContext = _selectedPackageData?["isPerMatch"] ?? false;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardWhite,
        borderRadius: BorderRadius.circular(24),
        boxShadow: _softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isMatchContext ? "NUMBER OF MATCHES" : "QUANTITY PACKS",
            style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: textDeepIndigo),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _quantityController,
            keyboardType: TextInputType.number,
            onChanged: (val) {
              setState(() {
                _purchaseQuantity = int.tryParse(val) ?? 1;
                if (_purchaseQuantity < 1) _purchaseQuantity = 1;
              });
            },
            decoration: InputDecoration(
              hintText: isMatchContext
                  ? "Enter match quantity"
                  : "Enter purchase quantity multiplier",
              filled: true,
              fillColor: bgIceGray,
              prefixIcon: Icon(
                  isMatchContext
                      ? Icons.ondemand_video
                      : Icons.unarchive_outlined,
                  color: textSlateGray),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveTotalSummaryDisplay() {
    int unitPrice = _selectedPackageData?["priceRaw"] ?? 0;
    int grandTotal = unitPrice * _purchaseQuantity;
    bool isMatchContext = _selectedPackageData?["isPerMatch"] ?? false;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [accentRed, darkCrimson],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: _softShadow,
      ),
      child: Column(
        children: [
          const Text(
            "SUBTOTAL AMOUNT",
            style: TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.8),
          ),
          const SizedBox(height: 10),
          Text(
            "৳$grandTotal",
            style: const TextStyle(
                fontSize: 38, fontWeight: FontWeight.w900, color: Colors.white),
          ),
          const SizedBox(height: 10),
          Text(
            "${_selectedPackageData?["title"] ?? ''} • $_purchaseQuantity ${isMatchContext ? "Match(es)" : "Unit Packs"}",
            textAlign: TextAlign.center,
            style: const TextStyle(
                color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildDynamicActionPurchaseButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton.icon(
        onPressed: handleAddItemToCart,
        icon: const Icon(Icons.add_shopping_cart_outlined),
        label: const Text(
          "ADD TO SHOPPING CART",
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryBlue,
          foregroundColor: Colors.white,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          elevation: 2,
        ),
      ),
    );
  }
}
