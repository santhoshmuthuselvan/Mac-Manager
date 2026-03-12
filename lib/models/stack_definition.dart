import 'package:flutter/material.dart';

class StackDefinition {
  final String id;
  final String title;
  final String description;
  final List<String> formulae;
  final List<String> casks;
  final IconData icon;
  final Color color;
  final bool isRecommended;

  StackDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.formulae,
    required this.casks,
    required this.icon,
    required this.color,
    this.isRecommended = false,
  });

  static List<StackDefinition> get defaultStacks => [
    StackDefinition(
      id: 'web-dev',
      title: 'Web Developer',
      description: 'The essential toolkit for modern web development.',
      formulae: ['node', 'git', 'pnpm', 'yarn'],
      casks: ['visual-studio-code', 'google-chrome', 'postman', 'docker'],
      icon: Icons.code_rounded,
      color: Colors.blueAccent,
      isRecommended: true, // Let's recommend Web Dev as default
    ),
    StackDefinition(
      id: 'mobile-dev',
      title: 'Mobile App Developer',
      description: 'Flutter, Android, and iOS development ready.',
      formulae: ['flutter', 'cocoapods'],
      casks: ['android-studio', 'visual-studio-code', 'xcode'],
      icon: Icons.smartphone_rounded,
      color: Colors.purpleAccent,
    ),
    StackDefinition(
      id: 'data-science',
      title: 'Data Scientist',
      description: 'Python, Jupyter, and data analysis tools.',
      formulae: ['python@3.11', 'r', 'postgresql'],
      casks: ['anaconda', 'table-plus', 'docker'],
      icon: Icons.analytics_rounded,
      color: Colors.tealAccent,
    ),
    StackDefinition(
      id: 'backend-dev',
      title: 'Backend Engineer',
      description: 'Databases, containers, and server-side runtimes.',
      formulae: ['go', 'rust', 'docker', 'mysql', 'redis'],
      casks: ['insomnia', 'docker', 'table-plus'],
      icon: Icons.dns_rounded,
      color: Colors.orangeAccent,
    ),
  ];
}
