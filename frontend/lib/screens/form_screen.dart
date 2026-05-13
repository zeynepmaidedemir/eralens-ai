import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';

import '../api_service.dart';
import '../data/destination_data.dart';
import '../models.dart';
import 'result_screen.dart';

/// Android emulator reaches the host machine via 10.0.2.2 (not 127.0.0.1).
String _apiBaseUrl() {
  if (kIsWeb) return 'http://localhost:8000';
  if (defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:8000';
  }
  return 'http://127.0.0.1:8000';
}

class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _budgetController = TextEditingController();
  final _interestsController = TextEditingController();
  final _concernController = TextEditingController();

  String? _country;
  String? _city;
  int _durationMonths = 5;
  String _personality = 'balanced';

  bool _loading = false;

  late final ApiService _api = ApiService(baseUrl: _apiBaseUrl());

  @override
  void dispose() {
    _budgetController.dispose();
    _interestsController.dispose();
    _concernController.dispose();
    super.dispose();
  }

  void _fillDemoInput() {
    setState(() {
      _country = 'Poland';
      _city = 'Krakow';
      _budgetController.text = '600';
      _durationMonths = 5;
      _personality = 'balanced';
      _interestsController.text = 'technology, travel, student events';
      _concernController.text = 'cost of living and making friends';
    });
  }

  String? _validateCountry(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please select a country.';
    }
    return null;
  }

  String? _validateCity(String? value) {
    if (_country == null) {
      return 'Select a country first.';
    }
    if (value == null || value.isEmpty) {
      return 'Please select a city.';
    }
    final allowed = citiesForCountry(_country);
    if (!allowed.contains(value)) {
      return 'City does not match the selected country.';
    }
    return null;
  }

  String? _validateBudget(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Monthly budget is required.';
    }
    final parsed = int.tryParse(value.trim());
    if (parsed == null) {
      return 'Enter a whole number (EUR).';
    }
    if (parsed < 100 || parsed > 5000) {
      return 'Budget must be between 100 and 5000 EUR.';
    }
    return null;
  }

  String? _validateInterests(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Add at least one interest.';
    }
    final items = value
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (items.isEmpty) {
      return 'Add at least one interest.';
    }
    if (items.length > 8) {
      return 'Use at most 8 interests.';
    }
    for (final item in items) {
      if (item.length > 80) {
        return 'Each interest must be at most 80 characters.';
      }
    }
    return null;
  }

  String? _validateConcern(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please describe your biggest concern.';
    }
    final len = value.trim().length;
    if (len < 5) {
      return 'Concern must be at least 5 characters.';
    }
    if (len > 200) {
      return 'Concern must be at most 200 characters.';
    }
    return null;
  }

  String _friendlyNetworkMessage(Object error) {
    final text = error.toString().toLowerCase();
    if (text.contains('connection refused') ||
        text.contains('failed host lookup') ||
        text.contains('network is unreachable')) {
      return 'Cannot reach the server. Is the backend running, and is the device URL correct?';
    }
    if (text.contains('timed out') || text.contains('timeout')) {
      return 'The request timed out. Check your network and try again.';
    }
    return 'Something went wrong. Please try again.';
  }

  Future<void> _submit() async {
    if (_loading) {
      return;
    }

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) {
      return;
    }

    setState(() => _loading = true);

    final budget = int.parse(_budgetController.text.trim());
    final interests = _interestsController.text
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final request = SimulationRequest(
      city: _city!.trim(),
      country: _country!.trim(),
      monthlyBudget: budget,
      durationMonths: _durationMonths,
      personality: _personality,
      interests: interests,
      concern: _concernController.text.trim(),
    );

    try {
      final result = await _api.generateSimulation(request);
      if (!mounted) {
        return;
      }
      await Navigator.of(context).push(
        PageRouteBuilder<void>(
          transitionDuration: const Duration(milliseconds: 420),
          pageBuilder: (_, __, ___) => ResultScreen(result: result),
          transitionsBuilder: (_, animation, __, child) {
            final curved = CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.05),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        ),
      );
    } on ValidationApiException catch (e) {
      if (!mounted) {
        return;
      }
      final detailText = e.fieldMessages.isEmpty ? '' : '\n${e.fieldMessages.take(4).join('\n')}';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${e.message}$detailText'),
          duration: const Duration(seconds: 6),
        ),
      );
    } on ServerApiException catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_friendlyNetworkMessage(e))),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final countries = sortedCountries();
    final cityOptions = citiesForCountry(_country);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF7768FF), Color(0xFF4D8BFF), Color(0xFFFF9A7A)],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              SingleChildScrollView(
                padding: const EdgeInsets.all(18),
                child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Erasmus City Simulation',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text('Plan your new life before you fly.'),
                    const SizedBox(height: 14),
                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: _loading ? null : _fillDemoInput,
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('Use Demo Input'),
                      ),
                    ),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      value: _country,
                      items: countries
                          .map(
                            (c) => DropdownMenuItem(value: c, child: Text(c)),
                          )
                          .toList(),
                      onChanged: _loading
                          ? null
                          : (value) {
                              setState(() {
                                _country = value;
                                _city = null;
                              });
                            },
                      decoration: _inputDecoration('Country'),
                      validator: _validateCountry,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<String>(
                      value: _city,
                      items: _country == null
                          ? const [
                              DropdownMenuItem<String>(
                                value: null,
                                enabled: false,
                                child: Text('Select country first'),
                              ),
                            ]
                          : cityOptions
                              .map(
                                (c) => DropdownMenuItem(value: c, child: Text(c)),
                              )
                              .toList(),
                      onChanged: (_loading || _country == null)
                          ? null
                          : (value) => setState(() => _city = value),
                      decoration: _inputDecoration('City'),
                      validator: _validateCity,
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: TextFormField(
                        controller: _budgetController,
                        keyboardType: TextInputType.number,
                        validator: _validateBudget,
                        decoration: _inputDecoration('Monthly budget (EUR)'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      value: _durationMonths,
                      items: List.generate(
                        12,
                        (i) => DropdownMenuItem(value: i + 1, child: Text('${i + 1} months')),
                      ),
                      onChanged: _loading
                          ? null
                          : (value) => setState(() => _durationMonths = value ?? 1),
                      decoration: _inputDecoration('Duration'),
                    ),
                    const SizedBox(height: 8),
                    const Text('Personality type'),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: _personality,
                      items: const [
                        DropdownMenuItem(value: 'introvert', child: Text('Introvert')),
                        DropdownMenuItem(value: 'balanced', child: Text('Balanced')),
                        DropdownMenuItem(value: 'extrovert', child: Text('Extrovert')),
                      ],
                      onChanged: _loading
                          ? null
                          : (value) => setState(() => _personality = value ?? 'balanced'),
                      decoration: _inputDecoration('Select personality'),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: TextFormField(
                        controller: _interestsController,
                        validator: _validateInterests,
                        decoration: _inputDecoration('Interests (comma separated)'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: TextFormField(
                        controller: _concernController,
                        maxLines: 3,
                        validator: _validateConcern,
                        decoration: _inputDecoration('Biggest concern'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _loading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF5B5EF7),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: _loading
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Generate EraLens Simulation'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
              if (_loading)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withOpacity(0.25),
                    child: Center(
                      child: Card(
                        elevation: 12,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 22),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const SizedBox(
                                width: 36,
                                height: 36,
                                child: CircularProgressIndicator(strokeWidth: 3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Building your EraLens report…',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: Colors.indigo.shade900,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'AI is simulating your city',
                                style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: Color(0xFFD9D9F5)),
      ),
    );
  }
}
