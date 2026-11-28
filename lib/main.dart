import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
void main() {
  runApp(const SmartCareer());
}

class SmartCareer extends StatelessWidget {
  const SmartCareer({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'SmartCareer',
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        colorSchemeSeed: Colors.deepPurpleAccent,
        scaffoldBackgroundColor: const Color(0xFF0B1020),
      ),
      home: const CareerHome(),
    );
  }
}

class CareerHome extends StatefulWidget {
  const CareerHome({super.key});

  @override
  State<CareerHome> createState() => _CareerHomeState();
}

class _CareerHomeState extends State<CareerHome> {
  final List<Map<String, String>> jobs = [];

  final statuses = [
    'Applied',
    'Interview',
    'Selected',
    'Rejected',
  ];

  final preparation = <String, bool>{
    'Prepare self introduction': false,
    'Update resume': false,
    'Research company': false,
    'Practice technical questions': false,
    'Practice HR questions': false,
    'Complete mock interview': false,
  };

  final skills = <String, bool>{
    'Dart Programming': false,
    'Flutter Development': false,
    'UI Design': false,
    'State Management': false,
    'API Integration': false,
    'Git and GitHub': false,
  };

  int page = 0;
  String search = '';
  String filter = 'All';

  final cardColor = const Color(0xFF192239);

@override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('jobs', jsonEncode(jobs));
    await prefs.setString('preparation', jsonEncode(preparation));
    await prefs.setString('skills', jsonEncode(skills));
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      final savedJobs = prefs.getString('jobs');
      final savedPrep = prefs.getString('preparation');
      final savedSkills = prefs.getString('skills');

      if (savedJobs != null) {
        jobs.clear();
        jobs.addAll(
          (jsonDecode(savedJobs) as List)
              .map((e) => Map<String, String>.from(e)),
        );
      }

      if (savedPrep != null) {
        preparation.addAll(
          Map<String, bool>.from(jsonDecode(savedPrep)),
        );
      }

      if (savedSkills != null) {
        skills.addAll(
          Map<String, bool>.from(jsonDecode(savedSkills)),
        );
      }
    });
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  int count(String status) {
    return jobs.where((job) => job['status'] == status).length;
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Selected':
        return Colors.greenAccent;
      case 'Interview':
        return Colors.orangeAccent;
      case 'Rejected':
        return Colors.redAccent;
      default:
        return Colors.lightBlueAccent;
    }
  }

  Future<void> addJob([int? index]) async {
    final old = index == null ? null : jobs[index];

    String company = old?['company'] ?? '';
    String role = old?['role'] ?? '';
    String status = old?['status'] ?? 'Applied';
    String date = old?['date'] ?? formatDate(DateTime.now());
    String interview = old?['interview'] ?? '';
    String error = '';

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, update) {
            return AlertDialog(
              backgroundColor: cardColor,
              title: Text(
                index == null ? 'Add Application' : 'Edit Application',
              ),
              content: SingleChildScrollView(
                child: SizedBox(
                  width: 380,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        initialValue: company,
                        onChanged: (value) => company = value,
                        decoration: const InputDecoration(
                          labelText: 'Company Name',
                          prefixIcon: Icon(Icons.business),
                        ),
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        initialValue: role,
                        onChanged: (value) => role = value,
                        decoration: const InputDecoration(
                          labelText: 'Job Role',
                          prefixIcon: Icon(Icons.work_outline),
                        ),
                      ),
                      const SizedBox(height: 15),
                      DropdownButton<String>(
                        value: status,
                        isExpanded: true,
                        items: statuses.map((item) {
                          return DropdownMenuItem(
                            value: item,
                            child: Text(item),
                          );
                        }).toList(),
                        onChanged: (value) {
                          update(() => status = value!);
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.calendar_today),
                        title: const Text('Application Date'),
                        subtitle: Text(date),
                        onTap: () async {
                          final selected = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );

                          if (selected != null && context.mounted) {
                            update(() {
                              date = formatDate(selected);
                            });
                          }
                        },
                      ),
                      ListTile(
                        leading: const Icon(Icons.event),
                        title: const Text('Interview Schedule'),
                        subtitle: Text(
                          interview.isEmpty
                              ? 'Choose date and time'
                              : interview,
                        ),
                        onTap: () async {
                          final selected = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2100),
                          );

                          if (selected == null || !context.mounted) {
                            return;
                          }

                          final time = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.now(),
                          );

                          if (time != null && context.mounted) {
                            update(() {
                              interview =
                                  '${formatDate(selected)} - ${time.format(context)}';
                            });
                          }
                        },
                      ),
                      if (interview.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            update(() => interview = '');
                          },
                          child: const Text('Clear Schedule'),
                        ),
                      if (error.isNotEmpty)
                        Text(
                          error,
                          style: const TextStyle(
                            color: Colors.redAccent,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (company.trim().isEmpty ||
                        role.trim().isEmpty) {
                      update(() {
                        error = 'Enter company and job role';
                      });
                      return;
                    }

                    final job = {
                      'company': company.trim(),
                      'role': role.trim(),
                      'status': status,
                      'date': date,
                      'interview': interview,
                    };

                    setState(() {
                      if (index == null) {
                        jobs.insert(0, job);
                      } else {
                        jobs[index] = job;
                      }
                    });
                    saveData();
                    Navigator.pop(dialogContext);
                  },
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget statCard(
    String label,
    int value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 10),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget dashboard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            return GridView.count(
              crossAxisCount:
                  constraints.maxWidth > 650 ? 4 : 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent: 135,
              children: [
                statCard(
                  'Applications',
                  jobs.length,
                  Icons.work,
                  Colors.purpleAccent,
                ),
                statCard(
                  'Interviews',
                  count('Interview'),
                  Icons.event,
                  Colors.orangeAccent,
                ),
                statCard(
                  'Selected',
                  count('Selected'),
                  Icons.check_circle,
                  Colors.greenAccent,
                ),
                statCard(
                  'Rejected',
                  count('Rejected'),
                  Icons.cancel,
                  Colors.redAccent,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 25),
        FilledButton.icon(
          onPressed: () => addJob(),
          icon: const Icon(Icons.add),
          label: const Text('Add Job Application'),
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF7950E9),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.all(18),
          ),
        ),
        const SizedBox(height: 25),
        const Text(
          'My Applications',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        TextFormField(
          initialValue: search,
          onChanged: (value) {
            setState(() => search = value);
          },
          decoration: InputDecoration(
            hintText: 'Search company or role',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: cardColor,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
            ),
          ),
        ),
        const SizedBox(height: 15),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: ['All', ...statuses].map((item) {
            return ChoiceChip(
              label: Text(item),
              selected: filter == item,
              onSelected: (_) {
                setState(() => filter = item);
              },
            );
          }).toList(),
        ),
        const SizedBox(height: 15),
        if (jobs.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(25),
              child: Text('No applications yet'),
            ),
          ),
        for (int i = 0; i < jobs.length; i++)
          if ((filter == 'All' ||
                  jobs[i]['status'] == filter) &&
              ('${jobs[i]['company']} ${jobs[i]['role']}')
                  .toLowerCase()
                  .contains(search.toLowerCase()))
            jobCard(i),
      ],
    );
  }

  Widget jobCard(int index) {
    final job = jobs[index];

    return Card(
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  child: Icon(Icons.business),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job['company']!,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(job['role']!),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => addJob(index),
                  icon: const Icon(Icons.edit_outlined),
                ),
                IconButton(
                  onPressed: () {
                    setState(() => jobs.removeAt(index));
                    saveData();
                  },
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.redAccent,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Chip(
              label: Text(
                job['status']!,
                style: TextStyle(
                  color: statusColor(job['status']!),
                ),
              ),
            ),
            Text('Applied: ${job['date']}'),
            if (job['interview']!.isNotEmpty)
              Text(
                'Interview: ${job['interview']}',
                style: const TextStyle(
                  color: Colors.orangeAccent,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget checklist(
    String title,
    Map<String, bool> items,
  ) {
    int completed =
        items.values.where((value) => value).length;

    double progress = completed / items.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color(0xFF7950E9),
                Color(0xFF382168),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Your Progress'),
              const SizedBox(height: 10),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                color: Colors.greenAccent,
              ),
              const SizedBox(height: 12),
              Text('$completed of ${items.length} completed'),
            ],
          ),
        ),
        const SizedBox(height: 20),
        ...items.keys.map((item) {
          return Card(
            color: cardColor,
            child: CheckboxListTile(
              title: Text(item),
              value: items[item],
              onChanged: (value) {
                setState(() {
                  items[item] = value ?? false;
                });
                saveData();
              },
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF281742),
              Color(0xFF0B1020),
              Color(0xFF14243B),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 950),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.rocket_launch,
                        color: Colors.purpleAccent,
                        size: 38,
                      ),
                      SizedBox(width: 12),
                      Text(
                        'SmartCareer',
                        style: TextStyle(
                          fontSize: 29,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Build skills. Track jobs. Achieve success.',
                    style: TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 25),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF7950E9),
                          Color(0xFF382168),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Your Career Journey',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Your next opportunity starts here.',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 25),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    child: KeyedSubtree(
                      key: ValueKey(page),
                      child: page == 0
                          ? dashboard()
                          : page == 1
                              ? checklist(
                                  'Interview Preparation',
                                  preparation,
                                )
                              : checklist(
                                  'Skill Development',
                                  skills,
                                ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF141D31),
        selectedIndex: page,
        onDestinationSelected: (index) {
          setState(() => page = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            label: 'Preparation',
          ),
          NavigationDestination(
            icon: Icon(Icons.school_outlined),
            label: 'Skills',
          ),
        ],
      ),
    );
  }
}
