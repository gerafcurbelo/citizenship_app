// lib/features/home/presentation/pages/home_page.dart

import 'package:citizenship_app/features/reading/presentation/pages/reading_practice_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:citizenship_app/features/auth/domain/entities/user_entity.dart';
import 'package:citizenship_app/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:citizenship_app/features/civics_lessons/presentation/pages/topics_page.dart';
import 'package:citizenship_app/features/n400/presentation/pages/n400_wizard_page.dart';
import 'package:citizenship_app/features/n400/presentation/pages/n400_study_page.dart';
import 'package:citizenship_app/features/n400/domain/usecases/check_wizard_completion.dart';
import 'package:citizenship_app/core/services/service_locator.dart' as di;
import 'package:citizenship_app/core/services/logger_service.dart';

class HomePage extends StatefulWidget {
  final UserEntity user;

  const HomePage({super.key, required this.user});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final LoggerService _logger;
  bool _hasN400Profile = false;
  bool _isLoadingN400 = true;

  @override
  void initState() {
    super.initState();
    _logger = di.sl<LoggerService>();
    _logger.logScreenView('HomePage');
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkN400Profile();
    });
  }

  Future<void> _checkN400Profile() async {
    try {
      final checkWizard = di.sl<CheckWizardCompletion>();
      final result = await checkWizard(widget.user.uid);
      
      if (mounted) {
        setState(() {
          _hasN400Profile = result.fold((l) => false, (hasCompleted) => hasCompleted);
          _isLoadingN400 = false;
        });
      }
    } catch (e) {
      _logger.logError('Error checking N400 profile', error: e);
      if (mounted) {
        setState(() {
          _isLoadingN400 = false;
        });
      }
    }
  }

  String _getUserDisplayName() {
    if (widget.user.firstName != null && widget.user.firstName!.isNotEmpty) {
      return widget.user.firstName!;
    }
    if (widget.user.displayName != null && widget.user.displayName!.isNotEmpty) {
      return widget.user.displayName!;
    }
    return 'User';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, ${_getUserDisplayName()}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AuthBloc>().add(SignOutRequested());
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Profile Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Profile:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      leading: const Icon(Icons.email),
                      title: Text(widget.user.email ?? 'No email'),
                    ),
                    if (widget.user.fullAddress != null && widget.user.fullAddress!.isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.location_on),
                        title: Text(widget.user.fullAddress!),
                      ),
                    if (widget.user.zipCode != null && widget.user.zipCode!.isNotEmpty)
                      ListTile(
                        leading: const Icon(Icons.pin_drop),
                        title: Text('Zip Code: ${widget.user.zipCode}'),
                      ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Representatives Card (si existen)
            if (widget.user.localOfficials.isNotEmpty) ...[
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Representatives:',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ...widget.user.localOfficials.entries.map((entry) {
                        return ListTile(
                          dense: true,
                          leading: const Icon(Icons.account_circle, size: 20),
                          title: Text(
                            _formatOfficeName(entry.key),
                            style: const TextStyle(fontSize: 14),
                          ),
                          subtitle: Text(
                            entry.value,
                            style: const TextStyle(fontSize: 12),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Progress Card
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Your Progress:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListTile(
                      leading: const Icon(Icons.school),
                      title: const Text('Civics Progress'),
                      trailing: Text('${widget.user.civicProgress}%'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.assignment),
                      title: const Text('N-400 Progress'),
                      trailing: Text('${widget.user.n400Progress}%'),
                    ),
                    ListTile(
                      leading: const Icon(Icons.emoji_events),
                      title: const Text('Completed Topics'),
                      trailing: Text('${widget.user.completedTopics.length}'),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // N-400 Card
            if (_isLoadingN400)
              const Center(child: CircularProgressIndicator())
            else
              Card(
                elevation: 2,
                child: ListTile(
                  leading: Icon(
                    _hasN400Profile ? Icons.check_circle : Icons.pending,
                    color: _hasN400Profile ? Colors.green : Colors.orange,
                  ),
                  title: const Text('N-400 Interview Prep'),
                  subtitle: Text(
                    _hasN400Profile
                        ? 'Profile completed - Ready to practice!'
                        : 'Complete wizard to start preparing',
                  ),
                  trailing: _hasN400Profile ? const Icon(Icons.arrow_forward_ios, size: 16) : null,
                  onTap: () {
                    if (_hasN400Profile) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const N400StudyPage(),
                        ),
                      ).then((_) {
                        _checkN400Profile();
                        context.read<AuthBloc>().add(RefreshUserProfile());
                      });
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const N400WizardPage(),
                        ),
                      ).then((_) {
                        _checkN400Profile();
                        context.read<AuthBloc>().add(RefreshUserProfile());
                      });
                    }
                  },
                ),
              ),

            const SizedBox(height: 24),

            // Action Buttons
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
              ),
              onPressed: () {
                _logger.logEvent('start_lessons_pressed');
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const TopicsPage()),
                ).then((_) {
                  context.read<AuthBloc>().add(RefreshUserProfile());
                });
              },
              child: const Text('Start Civics Lessons'),
            ),

             const SizedBox(height: 12),

            // 🆕 AÑADE ESTE BOTÓN
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
                backgroundColor: Colors.teal, // Un color diferente para distinguirlo
              ),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ReadingPracticePage()),
                );
              },
              child: const Text('Start Reading Practice'),
            ),

            const SizedBox(height: 12),

            OutlinedButton.icon(
              icon: Icon(
                _hasN400Profile ? Icons.check_circle : Icons.create,
                size: 20,
              ),
              label: Text(
                _hasN400Profile ? 'Practice N-400 Interview' : 'Start N-400 Wizard',
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                textStyle: const TextStyle(fontSize: 18),
              ),
              onPressed: () {
                if (_hasN400Profile) {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const N400StudyPage()),
                  ).then((_) {
                    _checkN400Profile();
                    context.read<AuthBloc>().add(RefreshUserProfile());
                  });
                } else {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const N400WizardPage()),
                  ).then((_) {
                    _checkN400Profile();
                    context.read<AuthBloc>().add(RefreshUserProfile());
                  });
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  String _formatOfficeName(String key) {
    return key
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '')
        .join(' ');
  }
}