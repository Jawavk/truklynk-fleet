import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../common/widgets/app_button.dart';
import '../../../../common/widgets/app_colors.dart';
import '../../../../common/widgets/text_widget.dart';
import '../../bloc/confirm_order_bloc/confirm_order_bloc.dart';

class ConfirmPickup extends StatefulWidget {
  const ConfirmPickup({super.key});

  @override
  State<ConfirmPickup> createState() => _ConfirmPickupState();
}

class _ConfirmPickupState extends State<ConfirmPickup> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ConfirmOrderBloc()..add(LoadConfirmOrder()),
      child: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            leading: IconButton(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(Icons.cancel_outlined, color: Colors.white),
            ),
            title: TitleText(
              text: "Confirm Pickup",
              size: 22,
            ),
          ),
          body: Stack(
            children: [
              BlocBuilder<ConfirmOrderBloc, ConfirmOrderState>(
                builder: (context, state) {
                  if (state is ConfirmOrderLoaded) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 20),
                      child: Column(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(15),
                              gradient: LinearGradient(
                                colors: AppColors.gradient5,
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                            ),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(
                                      left: 12, top: 12),
                                  child: Row(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.center,
                                    children: [
                                      CircleAvatar(
                                        radius: 27,
                                        backgroundImage: NetworkImage(
                                            state.profileImageUrl),
                                        backgroundColor: Colors.white,
                                      ),
                                      const SizedBox(width: 15),
                                      Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          TitleText(text: state.userName),
                                          SubtitleText(
                                              text: state.userLocation),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Container(
                                  padding: const EdgeInsets.all(16.0),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: const Color(0xFF4B4949)),
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      TitleText(text: "Address of Order"),
                                      const SizedBox(height: 10),
                                      // From Address
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.location_on,
                                            color: Colors.white,
                                          ),
                                          SizedBox(width: 10),
                                          Expanded(
                                            child: Padding(
                                              padding:
                                              const EdgeInsets.all(8.0),
                                              child: Container(
                                                height: 45,
                                                alignment:
                                                Alignment.centerLeft,
                                                padding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 16),
                                                decoration: BoxDecoration(
                                                  color:
                                                  AppColors.borderDark,
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                      25),
                                                ),
                                                child: TitleText(
                                                    text: state.fromAddress),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      // To Address
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.location_on,
                                            color: AppColors.errorButton,
                                          ),
                                          SizedBox(width: 10),
                                          Expanded(
                                            child: Padding(
                                              padding:
                                              const EdgeInsets.all(8.0),
                                              child: Container(
                                                alignment:
                                                Alignment.centerLeft,
                                                padding:
                                                const EdgeInsets.symmetric(
                                                    horizontal: 16,
                                                    vertical: 8),
                                                decoration: BoxDecoration(
                                                  color:
                                                  AppColors.borderDark,
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                      25),
                                                ),
                                                child: TitleText(
                                                    text: state.toAddress),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(height: 6),
                                      Divider(
                                        color: AppColors.borderDark,
                                      ),
                                      // Phone Number Details
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            top: 6, bottom: 6),
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.phone,
                                                  size: 16,
                                                  color: Colors.white,
                                                ),
                                                Padding(
                                                  padding:
                                                  const EdgeInsets.only(
                                                      left: 8),
                                                  child: TitleText(
                                                    size: 13,
                                                    text:
                                                    "${state.deliveryAddress},${state.phoneNumber}",
                                                  ),
                                                ),
                                              ],
                                            ),
                                            Icon(
                                              Icons.chevron_right_rounded,
                                              size: 16,
                                              color: AppColors.borderLight,
                                            ),
                                          ],
                                        ),
                                      ),
                                      Divider(
                                        color: AppColors.borderDark,
                                      ),
                                      // Calendar Date Details
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            top: 6, bottom: 6),
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                          children: [
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.calendar_month,
                                                  size: 16,
                                                  color: Colors.white,
                                                ),
                                                Padding(
                                                  padding:
                                                  const EdgeInsets.only(
                                                      left: 8),
                                                  child: TitleText(
                                                    size: 13,
                                                    text: state.pickupDateTime,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      Divider(
                                        color: AppColors.borderDark,
                                      ),
                                      // Default Message Details
                                      Padding(
                                        padding:
                                        const EdgeInsets.only(top: 6),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Row(
                                                crossAxisAlignment:
                                                CrossAxisAlignment
                                                    .center,
                                                children: [
                                                  Icon(
                                                    Icons.message,
                                                    size: 16,
                                                    color: Colors.white,
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: Padding(
                                                      padding:
                                                      const EdgeInsets
                                                          .only(right: 40),
                                                      child: TitleText(
                                                        text: state
                                                            .defaultMessage,
                                                        maxLines: 2,
                                                        size: 13,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 10),
                          Container(
                            height: 65,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: AppColors.gradient5,
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 10),
                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      TitleText(
                                        text: "Total Cost",
                                        size: 13,
                                      ),
                                      SubtitleText(
                                        size: 10,
                                        text:
                                        "(Including of all tax by organization)",
                                      ),
                                    ],
                                  ),
                                  SizedBox(width: 15),
                                  Align(
                                    alignment: Alignment.center,
                                    child: TitleText(
                                        text: state.totalCost.toString()),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 50),
                        ],
                      ),
                    );
                  }
                  return SizedBox();
                },
              ),
              // Bottom Button
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  width: double.infinity,
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Button(
                      label: "Pick Order",
                      onPressed: () {
                        Navigator.pushNamed(context, '/RouteDetails');
                      },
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
}