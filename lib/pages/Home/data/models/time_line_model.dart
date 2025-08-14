import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/home_bloc.dart';
import '../../bloc/home_event.dart';
import '../../bloc/home_state.dart';
import '../../presentation/constants/home_theme.dart';

class TimelineItem extends StatefulWidget {
  final String title;
  final String subtitle;
  final String time;
  final bool isFirst;
  final bool hasError;
  final String? errorTitle;
  final String? errorSubtitle;
  final String? errorDescription;

  const TimelineItem({
    Key? key,
    required this.title,
    required this.subtitle,
    required this.time,
    this.isFirst = false,
    this.hasError = false,
    this.errorTitle,
    this.errorSubtitle,
    this.errorDescription,
  }) : super(key: key);

  @override
  _TimelineItemState createState() => _TimelineItemState();
}

class _TimelineItemState extends State<TimelineItem> {
   HomeBloc homeBloc = HomeBloc(); // Get HomeBloc from context
   bool showErrorDetails = false;

  @override
  void initState() {
    super.initState();
    // Initialize the HomeBloc using BlocProvider.of() to access the shared instance
  }

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40,
            child: Column(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(width: 2),
                    color: widget.isFirst ? Colors.red : Colors.white,
                  ),
                  child: ClipOval(
                    child: Center(
                      child: widget.hasError
                          ? Image.asset(
                        'assets/images/location.png',
                        width: 20,
                        height: 20,
                        fit: BoxFit.cover,
                      )
                          : Image.asset(
                        'assets/images/truck_load.png',
                        width: 20,
                        height: 20,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
                if (!widget.isFirst)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: Colors.grey[700],
                    ),
                  ),
              ],
            ),
          ),

          // Content Section
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title, Time, and IconButton for error toggle
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              widget.subtitle,
                              style: const TextStyle(
                                color: HomeTheme.textGrey,
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // IconButton to toggle error details
                      IconButton(
                        icon: Icon(
                          homeBloc.state is HomeButtonSelected &&
                              (homeBloc.state as HomeButtonSelected).showErrorDetails
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,                          color: Colors.white,
                        ),
                        onPressed: () {
                          homeBloc.add(
                            ToggleErrorDropdownEvent(
                              showErrorDetails: !(homeBloc.state is HomeButtonSelected &&
                                  (homeBloc.state as HomeButtonSelected).showErrorDetails),
                            ),
                          );
                        },
                      ),

                      if (widget.time.isNotEmpty)
                        Flexible(
                          child: Text(
                            widget.time,
                            style: TextStyle(
                              color: widget.isFirst ? Colors.green : Colors.red,
                              fontSize: 14,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                  ),

                  // Show error details only when the button is clicked and hasError is true
                  BlocProvider(
                    create: (_) => homeBloc,
                    child: BlocConsumer<HomeBloc, HomeState>(
                      listener: (context, state) {
                        // if(state is HomeButtonSelected){
                        //   showErrorDetails = state.showErrorDetails;
                        // }
                      },
                      builder: (context, state) {
                        if (widget.hasError && state is HomeButtonSelected && state.showErrorDetails) {
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.grey[900],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.errorTitle ?? '',
                                    style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 12,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.errorSubtitle ?? '',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    widget.errorDescription ?? '',
                                    style: TextStyle(
                                      color: Colors.grey[400],
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
