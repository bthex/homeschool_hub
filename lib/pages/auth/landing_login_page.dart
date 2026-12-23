import 'package:flutter/material.dart';

import 'feature_bullet.dart';

class LandingLoginPage extends StatefulWidget {
  final void Function({required bool isParent, required String userIdentifier})
  onAuthenticated;

  const LandingLoginPage({super.key, required this.onAuthenticated});

  @override
  State<LandingLoginPage> createState() => _LandingLoginPageState();
}

class _LandingLoginPageState extends State<LandingLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _identifierController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isParentRole = true;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _identifierController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSignIn() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onAuthenticated(
      isParent: _isParentRole,
      userIdentifier: _identifierController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final isWide = constraints.maxWidth >= 780;
                  final heroSection = _buildHeroDescription(
                    colorScheme,
                    textTheme,
                  );
                  final loginSection = _buildLoginCard(colorScheme, textTheme);

                  if (isWide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(flex: 6, child: heroSection),
                        const SizedBox(width: 40),
                        Expanded(flex: 5, child: loginSection),
                      ],
                    );
                  }

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      heroSection,
                      const SizedBox(height: 28),
                      loginSection,
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroDescription(ColorScheme colorScheme, TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.auto_stories,
                size: 16,
                color: colorScheme.onPrimaryContainer,
              ),
              const SizedBox(width: 6),
              Text(
                'Web • iOS • Android',
                style: textTheme.labelMedium?.copyWith(
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Homeschool Hub',
          style: textTheme.displaySmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'One calm workspace combining structured daily assignments, interest-led discovery shelves, in-app learning shortcuts, and flexible modular lesson planning.',
          style: textTheme.titleMedium?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        const FeatureBullet(
          icon: Icons.check_circle_outline,
          title: 'Today’s Focus & In-App Shortcuts',
          subtitle: 'Students see clear daily tasks and launch tools like TypingClub or Epic right inside the hub.',
        ),
        const SizedBox(height: 14),
        const FeatureBullet(
          icon: Icons.explore_outlined,
          title: 'Discovery Shelves ("Epic Lounge")',
          subtitle: 'Curated reading, audio, and topic collections encourage self-directed exploration.',
        ),
        const SizedBox(height: 14),
        const FeatureBullet(
          icon: Icons.calendar_view_week_outlined,
          title: 'Modular Lesson Rescheduling',
          subtitle: 'Move individual lessons or push unfinished work forward by +1 day without rebuilding your calendar.',
        ),
      ],
    );
  }

  Widget _buildLoginCard(ColorScheme colorScheme, TextTheme textTheme) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Sign in to your Hub',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Choose Parent / Planner mode or Student Dashboard access.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 18),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(
                    value: true,
                    icon: Icon(Icons.admin_panel_settings_outlined),
                    label: Text('Parent'),
                  ),
                  ButtonSegment(
                    value: false,
                    icon: Icon(Icons.school_outlined),
                    label: Text('Student'),
                  ),
                ],
                selected: {_isParentRole},
                onSelectionChanged: (selection) {
                  setState(() {
                    _isParentRole = selection.first;
                    _identifierController.clear();
                    _passwordController.clear();
                  });
                },
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _identifierController,
                keyboardType: _isParentRole
                    ? TextInputType.emailAddress
                    : TextInputType.text,
                decoration: InputDecoration(
                  labelText: _isParentRole
                      ? 'Parent Email'
                      : 'Student Name or Family Code',
                  prefixIcon: Icon(
                    _isParentRole ? Icons.email_outlined : Icons.person_outline,
                  ),
                  border: const OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return _isParentRole
                        ? 'Enter your email address'
                        : 'Enter a student name or family code';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: _isParentRole ? 'Password' : 'Student PIN',
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                    onPressed: () {
                      setState(() => _obscurePassword = !_obscurePassword);
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return _isParentRole
                        ? 'Enter your password'
                        : 'Enter your student PIN';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: _handleSignIn,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: Text(
                  _isParentRole ? 'Enter Parent Planner' : 'Open Student Hub',
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () {
                  widget.onAuthenticated(
                    isParent: _isParentRole,
                    userIdentifier: _isParentRole ? 'Parent Demo' : 'Leo',
                  );
                },
                child: const Text('Continue with Demo Family Account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
