import 'package:flutter/material.dart';

class UsersFilterRow extends StatelessWidget {
  const UsersFilterRow({
    super.key,
    required this.cities,
    required this.selectedCity,
    required this.onSelected,
  });

  final List<String> cities;
  final String? selectedCity;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    if (cities.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 48,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: const Text('All'),
              selected: selectedCity == null,
              onSelected: (_) => onSelected(null),
            ),
          ),
          for (final city in cities)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: FilterChip(
                label: Text(city),
                selected: selectedCity == city,
                onSelected: (_) => onSelected(city),
              ),
            ),
        ],
      ),
    );
  }
}
