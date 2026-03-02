import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ZoneScreen extends StatefulWidget {
  const ZoneScreen({super.key});

  @override
  State<ZoneScreen> createState() => _ZoneScreenState();
}

class _ZoneScreenState extends State<ZoneScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2), // slide up from bottom
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    // Start animation after build
    Future.delayed(const Duration(milliseconds: 200), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF6FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF171476),
        title: const Text(
          "Police Zones",
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => context.go("/user/home"),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: Column(
                children: [
                  buildZoneCard(context, "Zone 1", [
                    {
                      "title": "ACP City",
                      "stations": [
                        "City Chowk",
                        "Kranti Chowk",
                        "Begumpura",
                        "Vedantnagar",
                      ],
                    },
                    {
                      "title": "ACP Chavani",
                      "stations": [
                        "Chavani",
                        "Daulatabad",
                        "Waluj",
                        "MIDC Waluj",
                      ],
                    },
                  ]),
                  const SizedBox(height: 16),
                  buildZoneCard(context, "Zone 2", [
                    {
                      "title": "ACP CIDCO",
                      "stations": ["Jinsi", "Mukundwadi", "MIDC Cidco"],
                    },
                    {
                      "title": "ACP Osmanpura",
                      "stations": [
                        "Harsul",
                        "JawaharNagar",
                        "Osmanpura",
                        "Satara",
                        "Pundliknagar",
                      ],
                    },
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildZoneCard(
    BuildContext context,
    String zoneTitle,
    List<Map<String, dynamic>> acpGroups,
  ) {
    return Card(
      elevation: 5,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Zone Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF171476),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                zoneTitle,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  letterSpacing: 1,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),

            // Reuse animated dropdown
            ...acpGroups.map((group) {
              return _AnimatedExpansionTile(
                title: group["title"],
                stations: List<String>.from(group["stations"]),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _AnimatedExpansionTile extends StatefulWidget {
  final String title;
  final List<String> stations;

  const _AnimatedExpansionTile({required this.title, required this.stations});

  @override
  State<_AnimatedExpansionTile> createState() => _AnimatedExpansionTileState();
}

class _AnimatedExpansionTileState extends State<_AnimatedExpansionTile>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;
  late AnimationController _controller;
  late Animation<double> _easeOutAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _easeOutAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
  }

  void _toggle() {
    setState(() {
      _expanded = !_expanded;
      if (_expanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: _toggle,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.account_balance, color: Colors.black54),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Color(0xFF171476),
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                    child: const Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
              SizeTransition(
                sizeFactor: _easeOutAnimation,
                child: Column(
                  children: widget.stations.map((station) {
                    return ListTile(
                      leading: const Icon(
                        Icons.local_police,
                        size: 18,
                        color: Colors.black54,
                      ),
                      title: Text(
                        station,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                      onTap: () {
                        showModalBottomSheet(
                          context: context,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          builder: (_) => Container(
                            padding: const EdgeInsets.all(20),
                            height: 200,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.local_police,
                                  size: 40,
                                  color: Color(0xFF171476),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  station,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  "More details about this police station will appear here.",
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
