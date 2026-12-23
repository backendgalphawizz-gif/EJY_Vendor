import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sixvalley_vendor_app/utill/color_resources.dart';
import 'package:sixvalley_vendor_app/utill/dimensions.dart';
import 'package:sixvalley_vendor_app/utill/styles.dart';
import 'package:sixvalley_vendor_app/view/screens/Service/MyBookingModel.dart';

class BookingStatusTimeline extends StatelessWidget {
  final Data booking;

  const BookingStatusTimeline({Key? key, required this.booking}) : super(key: key);

  String _format(DateTime? value) {
    if (value == null) return '—';
    return DateFormat('dd/MM/yy hh:mm a').format(value.toLocal());
  }

  @override
  Widget build(BuildContext context) {
    final steps = <_TimelineStep>[
      _TimelineStep(
        title: 'On The Way',
        time: booking.onTheWayAt,
        icon: Icons.directions_car_outlined,
      ),
      _TimelineStep(
        title: 'Started',
        time: booking.startedAt,
        icon: Icons.play_circle_outline_rounded,
      ),
      _TimelineStep(
        title: 'Completed',
        time: booking.completedAt,
        icon: Icons.check_circle_outline_rounded,
      ),
    ];

    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final done = step.time != null;
        final isLast = index == steps.length - 1;
        final color = done
            ? ColorResources.success
            : ColorResources.textSecondary(context);

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 32,
                child: Column(
                  children: [
                    Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        color: done
                            ? color.withOpacity(0.15)
                            : ColorResources.surfaceVariant(context),
                        shape: BoxShape.circle,
                        border: Border.all(color: color.withOpacity(.5)),
                      ),
                      child: Icon(step.icon, size: 16, color: color),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          color: ColorResources.border(context),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: Dimensions.space12),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : Dimensions.space16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        step.title,
                        style: robotoMedium.copyWith(
                          color: ColorResources.textPrimary(context),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        done ? _format(step.time) : 'Not yet',
                        style: ubuntuCaption.copyWith(
                          color: ColorResources.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}

class _TimelineStep {
  final String title;
  final DateTime? time;
  final IconData icon;

  const _TimelineStep({
    required this.title,
    required this.time,
    required this.icon,
  });
}
