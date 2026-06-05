import 'package:flutter/material.dart';
import '../models/route_leg_model.dart';
import '../models/journey_option_model.dart';

class RouteDetailsCard extends StatelessWidget{
  final List<RouteLeg> routeLegs;
  final bool isExpanded;
  final VoidCallback onToggle;
  final int selectedRouteIndex;
  final List<JourneyOption> journeyOptions;
  final Function(int) onRouteSelected;

  const RouteDetailsCard({
    super.key,
    required this.routeLegs,
    required this.isExpanded,
    required this.onToggle,
    required this.selectedRouteIndex,
    required this.journeyOptions,
    required this.onRouteSelected
  });

  @override
  Widget build(BuildContext context) {
    if (routeLegs.isEmpty){
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: onToggle,
      child: Card(
        margin: const EdgeInsets.all(12),
        elevation: 6,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
          height: isExpanded ? 360 : 76,
          child: isExpanded
              ? Column(
                  children: [
                    _buildRouteSelector(),

                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),

                      child: Row(
                        
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,

                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                              children: [
                                Text(_getRouteTitle(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold
                                ),
                                ),

                                _buildRouteSummary(),
                              ],
                              ),
                          ),

                          const Icon(
                            Icons.keyboard_arrow_down,
                            color: Colors.grey,
                          ),
                        ],
                      ),
                    ),                   

                    const Divider(height: 1),

                    Expanded(
                      child: ListView.builder(
                        itemCount: routeLegs.length,
                        itemBuilder: (context, legIndex) {
                          final leg = routeLegs[legIndex];
                          final steps = leg.steps;

                          final previousLeg = legIndex > 0 ? routeLegs[legIndex - 1] : null;

                          final interchangeName = _getInterchangeName(previousLeg, leg);

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (interchangeName != null)
                                _InterchangeTile(
                                  stationName: interchangeName
                                ),

                                _LegHeader(
                                  lineName: leg.lineName,
                                  color: leg.color,
                                  isWalking: leg.isWalking
                                ),

                                if (leg.isWalking)
                                  const _StationTile(
                                    stationName: "Walk to next station",
                                    // sequence: "",
                                    isInterchange: false
                                  ) else
                                    ...steps.map((step){
                                      final stationName = step['stop_name'] ?? 'Unknown Station';

                                      // final sequence = step['sequence']?.toString() ?? '';

                                      final isInterchange = interchangeName != null && stationName.toString().toUpperCase() ==
                                        interchangeName.toUpperCase();

                                      return _StationTile(
                                        stationName: stationName,
                                        // sequence: sequence,
                                        isInterchange: isInterchange
                                      );
                                    }
                                    ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                )
              : _CollapsedRouteTitle(
                  title: _getRouteTitle(),
                )
        ),
      ),
    );
  }

  String _getRouteTitle() {
    final stopNames = routeLegs
      .expand((leg) => leg.steps)
      .map((step) => step['stop_name']?.toString())
      .whereType<String>()
      .where((name) => name.trim().isNotEmpty)
      .toList();

    if (stopNames.length < 2) {
      return 'Route Details';
    }

    return '${stopNames.first} -> ${stopNames.last}';
  }

  Widget _buildRouteSelector(){
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 8
      ),
      child: Wrap(
        spacing: 8,

        children: List.generate(journeyOptions.length,(index){
          final option = journeyOptions[index];
          final isSelected = index == selectedRouteIndex;
          final minutes = (int.tryParse(option.duration) ?? 0) ~/60;

          return GestureDetector(
            onTap: () {
              onRouteSelected(index);
            },

            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),

              decoration: BoxDecoration(
                color: isSelected ? Colors.blue : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(20),
              ),

              child: Text(
                '$minutes min',
                style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.bold),
              ),
            ),
          );
        },
        ),
      ),
    );
  }

  Widget _buildRouteSummary(){
    if(journeyOptions.isEmpty){
      return const SizedBox.shrink();
    }

    final selected = journeyOptions[selectedRouteIndex];
    final minutes = (int.tryParse(selected.duration) ?? 0) ~/ 60 ;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),

      child: Text(
        '$minutes min - RM${selected.fare}',

        style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.grey),
      ),
    );
  }

  String? _getInterchangeName(RouteLeg? previousLeg, RouteLeg currentLeg){
    if (previousLeg == null) return null;

    if (previousLeg.steps.isEmpty || currentLeg.steps.isEmpty) return null;

    final previousLast = previousLeg.steps.last['stop_name']?.toString().toUpperCase();

    final currentFirst = currentLeg.steps.first['stop_name']?.toString().toUpperCase();

    if (previousLast != null && currentFirst != null && previousLast == currentFirst) {
      return currentLeg.steps.first['stop_name'];
    }

    return null;
  }
}

class _CollapsedRouteTitle extends StatelessWidget {
  final String title;

  const _CollapsedRouteTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          const Icon(
            Icons.route,
            color: Colors.orange,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Icon(
            Icons.keyboard_arrow_up,
            color: Colors.grey,
          ),
        ],
      ),
    );
  }
}

class _LegHeader extends StatelessWidget {
  final String lineName;
  final Color color;
  final bool isWalking;

  const _LegHeader ({
    required this.lineName,
    required this.color,
    required this.isWalking
  });

  @override
  Widget build (BuildContext context){
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color,
        child: Icon(
          isWalking ? Icons.directions_walk : Icons.train,
          color: Colors.white,
          size: 18,
        ),
      ),
      title: Text(
        isWalking ? 'Walk' : lineName,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _StationTile extends StatelessWidget {
  final String stationName;
  // final String sequence;
  final bool isInterchange;

  const _StationTile ({
    required this.stationName,
    // required this.sequence,
    required this.isInterchange
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(
        isInterchange ? Icons.swap_horiz : Icons.circle,
        size: isInterchange ? 22 : 10,
        color: isInterchange ? Colors.orange : Colors.grey,
      ),
      title: Text(
        stationName,
        style: TextStyle(fontWeight: isInterchange ? FontWeight.bold : FontWeight.normal),
      ),

      // subtitle: sequence.isEmpty ? null : Text('Sequence: $sequence'),
      trailing: isInterchange ? const Text('Interchange', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
      )
      : null
    );
  }
}

class _InterchangeTile extends StatelessWidget {
  final String stationName;

  const _InterchangeTile ({
    required this.stationName
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange)
      ),

      child: Row(
        children: [
          const Icon(Icons.swap_horiz, color: Colors.orange,),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Interchange at $stationName',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
