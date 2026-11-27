import 'dart:async';

import 'package:flutter/material.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../utils/app_colors.dart';

class _Offer {
  final String title;
  final String subtitle;
  final String emoji;
  final List<Color> colors;
  const _Offer(this.title, this.subtitle, this.emoji, this.colors);
}

const List<_Offer> _offers = [
  _Offer('50% OFF', 'Pehle order par\nCode: SWAAD50', '🍕', [
    AppColors.primary,
    Color(0xFFFF8C42),
  ]),
  _Offer('Free Delivery', '₹299 se upar ke orders\npar delivery free', '🛵', [
    Color(0xFF2E9E5B),
    Color(0xFF6BCB77),
  ]),
  _Offer('Coffee Time', 'Har coffee par\nflat 20% off', '☕', [
    Color(0xFF6F4E37),
    Color(0xFFB07D56),
  ]),
];

class OfferBanner extends StatefulWidget {
  const OfferBanner({super.key});

  @override
  State<OfferBanner> createState() => _OfferBannerState();
}

class _OfferBannerState extends State<OfferBanner>
    with SingleTickerProviderStateMixin {
  final PageController _controller = PageController(viewportFraction: 0.92);
  late final AnimationController _bob;
  Timer? _timer;
  int _current = 0;

  @override
  void initState() {
    super.initState();

    // Emoji upar-neeche tairne ke liye
    _bob = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    // Har 3 second mein agla banner
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_controller.hasClients) return;
      final int next = (_current + 1) % _offers.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bob.dispose();
    _controller.dispose();
    super.dispose();
  }

  Widget _circle(double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withAlpha(alpha.toInt()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: 160,
          child: PageView.builder(
            controller: _controller,
            itemCount: _offers.length,
            onPageChanged: (i) => setState(() => _current = i),
            itemBuilder: (context, i) {
              final offer = _offers[i];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  gradient: LinearGradient(
                    colors: offer.colors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: offer.colors.first.withAlpha(90),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(26),
                  child: Stack(
                    children: [
                      // Peeche ke gol shapes
                      Positioned(right: -30, top: -40, child: _circle(150, 35)),
                      Positioned(
                        right: 70,
                        bottom: -50,
                        child: _circle(110, 25),
                      ),
                      Positioned(
                        left: -20,
                        bottom: -30,
                        child: _circle(80, 20),
                      ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(22, 16, 10, 16),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    offer.title,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 26,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    offer.subtitle,
                                    style: TextStyle(
                                      color: Colors.white.withAlpha(230),
                                      fontSize: 12.5,
                                      height: 1.4,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Order now',
                                      style: TextStyle(
                                        color: offer.colors.first,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Tairta hua emoji
                            AnimatedBuilder(
                              animation: _bob,
                              builder: (context, child) {
                                final double t = Curves.easeInOut.transform(
                                  _bob.value,
                                );
                                return Transform.translate(
                                  offset: Offset(0, -10 * t),
                                  child: Transform.rotate(
                                    angle: (t - 0.5) * 0.2,
                                    child: child,
                                  ),
                                );
                              },
                              child: Text(
                                offer.emoji,
                                style: const TextStyle(fontSize: 70),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        SmoothPageIndicator(
          controller: _controller,
          count: _offers.length,
          effect: const ExpandingDotsEffect(
            dotHeight: 7,
            dotWidth: 7,
            activeDotColor: AppColors.primary,
            dotColor: Colors.black26,
          ),
        ),
      ],
    );
  }
}
