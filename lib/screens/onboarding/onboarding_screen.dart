import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../utils/app_colors.dart';
import '../../widgets/fade_slide.dart';

class _OnboardPage {
  final String emoji;
  final String title;
  final String subtitle;
  final List<Color> colors;

  const _OnboardPage({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.colors,
  });
}

const List<_OnboardPage> _pages = [
  _OnboardPage(
    emoji: '🍕',
    title: 'Apni pasand ka khana',
    subtitle:
        'Pizza, biryani, burger se lekar chai-coffee tak, sab kuch ek hi jagah.',
    colors: [Color(0xFFFFB199), Color(0xFFE4572E)],
  ),
  _OnboardPage(
    emoji: '🛵',
    title: 'Fatafat delivery',
    subtitle:
        'Order karo aur live dekho ki tumhara khana kahan tak pahuncha.',
    colors: [Color(0xFFF2B134), Color(0xFFE4572E)],
  ),
  _OnboardPage(
    emoji: '🎁',
    title: 'Dher saare offers',
    subtitle:
        'Coupon lagao, discount pao aur har order par bachat karo.',
    colors: [Color(0xFF6FCF97), Color(0xFF2E9E5B)],
  ),
];

class OnboardingScreen extends StatefulWidget {
  /// Onboarding khatam hone par AppRoot ko batane ke liye.
  final VoidCallback onDone;

  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    if (!mounted) return;
    widget.onDone();
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textTheme = Theme.of(context).textTheme;
    final softColor = isDark ? AppColors.darkTextSoft : AppColors.lightTextSoft;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: AnimatedOpacity(
                opacity: _isLast ? 0 : 1,
                duration: const Duration(milliseconds: 250),
                child: TextButton(
                  onPressed: _isLast ? null : _finish,
                  child: const Text('Skip'),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (context, i) {
                  final page = _pages[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _FloatingEmoji(page: page),
                        const SizedBox(height: 44),
                        FadeSlide(
                          delayMs: 150,
                          child: Text(
                            page.title,
                            textAlign: TextAlign.center,
                            style: textTheme.headlineMedium,
                          ),
                        ),
                        const SizedBox(height: 14),
                        FadeSlide(
                          delayMs: 300,
                          child: Text(
                            page.subtitle,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyLarge?.copyWith(
                              color: softColor,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SmoothPageIndicator(
              controller: _controller,
              count: _pages.length,
              effect: ExpandingDotsEffect(
                dotHeight: 8,
                dotWidth: 8,
                expansionFactor: 3.5,
                activeDotColor: AppColors.primary,
                dotColor: AppColors.primary.withAlpha(60),
              ),
            ),
            const SizedBox(height: 28),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _next,
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: Text(
                      _isLast ? 'Shuru karte hain' : 'Aage badho',
                      key: ValueKey(_isLast),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }
}

/// Upar-neeche tairta hua emoji, gradient circle ke andar.
class _FloatingEmoji extends StatefulWidget {
  final _OnboardPage page;

  const _FloatingEmoji({required this.page});

  @override
  State<_FloatingEmoji> createState() => _FloatingEmojiState();
}

class _FloatingEmojiState extends State<_FloatingEmoji>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final dy = Curves.easeInOut.transform(_controller.value) * 16 - 8;
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: Container(
        width: 240,
        height: 240,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: widget.page.colors,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.page.colors.last.withAlpha(90),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        alignment: Alignment.center,
        child: Text(widget.page.emoji, style: const TextStyle(fontSize: 110)),
      ),
    );
  }
}
