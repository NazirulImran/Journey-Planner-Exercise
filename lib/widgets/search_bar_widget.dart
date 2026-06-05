import 'package:flutter/material.dart';

class SearchBarWidget extends StatelessWidget {
  final TextEditingController fromController;

  final TextEditingController toController;

  final VoidCallback onFromTap;

  final VoidCallback onToTap;

  final Function(String) onFromChanged;

  final Function(String) onToChanged;

  final VoidCallback onFindRoute;

  final VoidCallback onClearRoute;

  const SearchBarWidget({
    super.key,
    required this.fromController,
    required this.toController,
    required this.onFromTap,
    required this.onToTap,
    required this.onFromChanged,
    required this.onToChanged,
    required this.onFindRoute,
    required this.onClearRoute,
  });

  @override
  Widget build(
    BuildContext context,
  ) {
    return Positioned(
      top: 16,
      left: 16,
      right: 16,
      child: Column(
        children: [
          // FROM FIELD
          Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(
              12,
            ),
            child: TextField(
              controller: fromController,
              decoration: InputDecoration(
                hintText: 'From Station',
                prefixIcon: const Icon(
                  Icons.trip_origin,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    12,
                  ),
                  borderSide: BorderSide.none,
                ),
              ),
              onTap: onFromTap,
              onChanged: onFromChanged,
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          // TO FIELD
          Material(
            elevation: 4,
            borderRadius: BorderRadius.circular(
              12,
            ),
            child: TextField(
              controller: toController,
              decoration: InputDecoration(
                hintText: 'To Destination',
                prefixIcon: const Icon(
                  Icons.location_on,
                ),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    12,
                  ),
                  borderSide: BorderSide.none,
                ),
              ),
              onTap: onToTap,
              onChanged: onToChanged,
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          Row(
            children: [
              // FIND ROUTE
              Expanded(
                child: ElevatedButton(
                  onPressed: onFindRoute,
                  child: const Text(
                    'Find Route',
                  ),
                ),
              ),

              const SizedBox(
                width: 12,
              ),

              // CLEAR ROUTE
              Expanded(
                child: ElevatedButton(
                  onPressed: onClearRoute,
                  child: const Text(
                    'Clear Route',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
