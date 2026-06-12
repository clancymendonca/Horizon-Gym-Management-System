import "package:flutter/material.dart";

import "login_screen.dart";

class LandingScreen extends StatelessWidget {
  const LandingScreen({super.key});

  void _openLogin(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            backgroundColor: const Color(0xFF0D0F14),
            title: const Text(
              "Horizon Gym",
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: FilledButton(
                  onPressed: () => _openLogin(context),
                  child: const Text("Admin Login"),
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _HeroSection(onLogin: () => _openLogin(context)),
                const _ProgramsSection(),
                const _PricingSection(),
                const _ContactFooter(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.onLogin});

  final VoidCallback onLogin;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF101C1C), Color(0xFF0D0F14)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
      child: Column(
        children: [
          const Icon(Icons.fitness_center, size: 72, color: Color(0xFF2CC295)),
          const SizedBox(height: 24),
          const Text(
            "MAKE YOUR BODY SHAPE",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "Train hard, stay consistent, and let us handle the rest.\n"
            "Members, packages, attendance and payments in one place.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
          ),
          const SizedBox(height: 32),
          FilledButton.icon(
            onPressed: onLogin,
            icon: const Icon(Icons.login),
            label: const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Text("Get Started"),
            ),
          ),
        ],
      ),
    );
  }
}

class _Program {
  const _Program(this.icon, this.title, this.description);

  final IconData icon;
  final String title;
  final String description;
}

class _ProgramsSection extends StatelessWidget {
  const _ProgramsSection();

  static const _programs = [
    _Program(
      Icons.fitness_center,
      "Strength Training",
      "Build muscle and power with free weights and machines.",
    ),
    _Program(
      Icons.directions_run,
      "Cardio & Conditioning",
      "Treadmills, rowers and HIIT classes to boost endurance.",
    ),
    _Program(
      Icons.self_improvement,
      "Mobility & Recovery",
      "Stretching, yoga and recovery sessions for longevity.",
    ),
    _Program(
      Icons.sports_mma,
      "Personal Training",
      "One-on-one coaching tailored to your goals.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: "Our Programs",
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth > 760 ? 4 : (constraints.maxWidth > 440 ? 2 : 1);
          final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: _programs
                .map(
                  (program) => SizedBox(
                    width: width,
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Icon(program.icon, size: 40, color: const Color(0xFF2CC295)),
                            const SizedBox(height: 12),
                            Text(
                              program.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              program.description,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}

class _Plan {
  const _Plan(this.name, this.price, this.period, this.perks, {this.highlighted = false});

  final String name;
  final String price;
  final String period;
  final List<String> perks;
  final bool highlighted;
}

class _PricingSection extends StatelessWidget {
  const _PricingSection();

  static const _plans = [
    _Plan(
      "General Membership",
      "Rs. 1,200",
      "per month",
      ["Full gym access", "Locker facility", "Open 6 AM - 10 PM"],
    ),
    _Plan(
      "General Membership",
      "Rs. 3,300",
      "per 3 months",
      ["Everything in monthly", "Save Rs. 300", "Free fitness assessment"],
      highlighted: true,
    ),
    _Plan(
      "Personal Training",
      "Rs. 6,000",
      "per month",
      ["Dedicated trainer", "Custom diet plan", "Weekly progress reviews"],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return _Section(
      title: "Pricing",
      child: LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth > 760 ? 3 : 1;
          final width = (constraints.maxWidth - (columns - 1) * 16) / columns;
          return Wrap(
            spacing: 16,
            runSpacing: 16,
            children: _plans
                .map(
                  (plan) => SizedBox(
                    width: width,
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: plan.highlighted
                            ? const BorderSide(color: Color(0xFF2CC295), width: 2)
                            : BorderSide.none,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Text(
                              plan.name,
                              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              plan.price,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF2CC295),
                              ),
                            ),
                            Text(plan.period, style: const TextStyle(color: Colors.white60)),
                            const SizedBox(height: 16),
                            ...plan.perks.map(
                              (perk) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    const Icon(Icons.check, size: 16, color: Color(0xFF2CC295)),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(perk, style: const TextStyle(fontSize: 13)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          );
        },
      ),
    );
  }
}

class _ContactFooter extends StatelessWidget {
  const _ContactFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: const Color(0xFF0A0C10),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: const Column(
        children: [
          Text(
            "Horizon Gym",
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
          ),
          SizedBox(height: 12),
          Wrap(
            spacing: 24,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _ContactItem(icon: Icons.location_on, text: "Main Street, Your City"),
              _ContactItem(icon: Icons.phone, text: "+94 77 123 4567"),
              _ContactItem(icon: Icons.email, text: "info@horizongym.example"),
            ],
          ),
          SizedBox(height: 16),
          Text(
            "Open Monday - Saturday, 6 AM - 10 PM",
            style: TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ContactItem extends StatelessWidget {
  const _ContactItem({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: const Color(0xFF2CC295)),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: Colors.white70, fontSize: 13)),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1000),
        child: Column(
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 24),
            child,
          ],
        ),
      ),
    );
  }
}
