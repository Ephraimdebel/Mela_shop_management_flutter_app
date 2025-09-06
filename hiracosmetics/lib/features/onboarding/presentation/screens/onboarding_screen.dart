import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hiracosmetics/features/onboarding/presentation/onboarding/onboarding_provider.dart';
import 'package:introduction_screen/introduction_screen.dart';
import '../../../../core/configs/router-configs/route_names.dart';
import '../../../../core/constants/constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends ConsumerWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      bottom: true,
      child: IntroductionScreen(
        pages: [
          PageViewModel(
            title: 'Track Your daily Revenue',
            body:
                'Keep track of your revenue, profit, and sales all in one place.',
            image: const Icon(Icons.monetization_on_outlined, size: 100),
          ),
          PageViewModel(
            title: 'Monitor your products',
            body: 'See your product and track the sold products over time.',
            image: const Icon(Icons.shopping_cart_outlined, size: 100),
          ),
          PageViewModel(
            title: 'Get Most Sold Products',
            body:
                'Set goals and stay motivated with our easy-to-use interface.',
            image: const Icon(Icons.trending_up, size: 100),
          ),
        ],
        showNextButton: true,
        next: const Text('Next'),
        done: const Text('Get Started'),
        onDone: () => _onDone(context, ref),
      ),
    );
  }

  Future<void> _onDone(BuildContext context, WidgetRef ref) async {
    final sh = await SharedPreferences.getInstance();
    await sh.setBool(hasOnboardingInitialized, true);

    // Update the Riverpod provider so GoRouter sees it
    ref.read(hasSeenOnboardingProvider.notifier).state = true;


    if (context.mounted) {
      context.pushReplacementNamed(RouteNames.products);
    }
  }
}
