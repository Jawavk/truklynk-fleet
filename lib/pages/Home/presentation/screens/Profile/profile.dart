import 'dart:convert';

import 'package:fleet/utils/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../common/models/header_model.dart';
import '../../../../../common/widgets/alert_dialog.dart';
import '../../../../../common/widgets/card.dart';
import '../../../../../common/widgets/custom_list_tile.dart';
import '../../../../../common/widgets/text_widget.dart';
import '../../../../../services/token_service.dart';
import '../../../../Auth/data/models/auth_model.dart';
import '../../../bloc/profile_bloc/profile_bloc.dart';
import '../../../bloc/profile_bloc/profile_event.dart';
import '../../../bloc/profile_bloc/profile_state.dart';
import '../../constants/home_theme.dart';
import '../../constants/profile_theme.dart';
import 'view_profile.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  TokenService tokenService = TokenService();
  ProfileBloc profileBloc = ProfileBloc();

  late Createuser? user;
  Future<Createuser?> getUser() async {
    return await tokenService.getUser();
  }

  final List<Map<String, String>> profileMenus = [
    // {
    //   "id": "faq",
    //   "name": "Frequently Asked Qusestions",
    //   "src": "assets/images/faq.png",
    // },
    // {
    //   "id": "terms",
    //   "name": "Terms",
    //   "src": "assets/images/lock.png",
    // },
    // {
    //   "id": "contact",
    //   "name": "Contact support",
    //   "src": "assets/images/Headset.png",
    // },
    // {
    //   "id": "setting",
    //   "name": "Setting",
    //   "src": "assets/images/settings.png",
    // },
    {
      "id": "logout",
      "name": "Logout",
      "src": "assets/images/logout.png",
    },
  ];

  @override
  void initState() {
    super.initState();
    _checkVehicleLinkStatus();
    // Trigger the vehicle fetch event with a sample vehicleId
    // homeBloc.add(FetchVehicleSnoEvent('40745353')); // Replace with actual vehicleId
  }

  Future<Createuser?> _getUserDetails() async {
    return await tokenService.getUser();
  }

  Future<void> _checkVehicleLinkStatus() async {
    user = await _getUserDetails();
    print('users${jsonEncode(user)}');
    if (user != null && user?.vehicleCode != null) {
      profileBloc.add(FetchVehicleSnoEvent(vehicleId: user!.vehicleCode!));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => profileBloc,
      child: SafeArea(
        child: Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            title: AppText(
              text: "Account",
              fontSize: 16,
              color: HomeTheme.whiteColor,
            ),
            automaticallyImplyLeading: true,
            iconTheme: IconThemeData(color: Colors.white),
          ),
          body:
              BlocConsumer<ProfileBloc, ProfileState>(listener: (context, state) {
            if (state is LogOutState) {
              Navigator.pushReplacementNamed(context, '/LoginScreen');
            }
          }, builder: (context, state) {
            return FutureBuilder<Createuser?>(
                future: getUser(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  } else if (!snapshot.hasData) {
                    return const Center(child: Text('No data found'));
                  }
                  final user = snapshot.data!;
                  return SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: CustomCard(
                              color: Colors.grey.shade900,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  children: [
                                    CustomListTile(
                                      leading: HeaderItem(
                                        widget: Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Container(
                                              height: 80,
                                              width: 100,
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                    color: Colors.white38),
                                                color: Colors.grey.shade900,
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Align(
                                                child: AppText(
                                                  text: "DN",
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        isExpanded: false,
                                      ),
                                      title: HeaderItem(
                                        isExpanded: true,
                                        widget: Container(
                                          margin: const EdgeInsets.only(left: 10),
                                          height: 80,
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              AppText(
                                                text: user.serviceProviders.isNotEmpty
                                                    ? (user.serviceProviders[0]['company_name'] ?? 'N/A')
                                                    : 'N/A', // Ensure it doesn't crash if list is empty
                                                fontSize: 16,
                                                color: Colors.white,
                                              ),
                                              SizedBox(height: 2),
                                              Row(
                                                children: [
                                                  Icon(
                                                    Icons.phone_android,
                                                    size: 16,
                                                  ),
                                                  AppText(
                                                    text: user.mobileNumber ?? 'N/A', // Handle null case
                                                    fontSize: 12,
                                                    color: Colors.white,
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Card(
                            color: Colors.grey.shade900,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    // Wrap the Column with Expanded
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AppText(
                                          text: "Personal Info",
                                          fontSize: 16,
                                          color: HomeTheme.whiteColor,
                                          fontWeight: FontWeight.normal,
                                        ),
                                        AppText(
                                          text:
                                              "Your name, ID card, email, address",
                                          fontSize: 14,
                                          color: HomeTheme.textGrey,
                                          fontWeight: FontWeight.normal,
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.arrow_forward_ios_rounded,
                                        size: 14),
                                    color: HomeTheme.textGrey,
                                    onPressed: () {
                                      final vehicleData = state is VehicleSnoFetchedState ? state.vehicleData : null;
                                      print('vehicleData: $VehicleSnoFetchedState');

                                      if (vehicleData != null) {
                                        print('vehicleData: ${jsonEncode(vehicleData.toJson())}');
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => ViewProfile(vehicleData: vehicleData),
                                          ),
                                        );
                                      } else {
                                        toast(message: "No vehicle data available.");
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(
                            height: 16,
                          ),
                          Card(
                            color: Colors.grey.shade900,
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                children: [
                                  for (int i = 0;
                                      i < profileMenus.length;
                                      i++) ...[
                                    InkWell(
                                      onTap: () async {
                                        if (profileMenus[i]['id'] == 'logout') {
                                          showCustomAlertDialog(
                                            dialogBackgroundColor:
                                                ProfileTheme.whiteColor,
                                            title: 'Notice',
                                            titleColor: Colors.black,
                                            context: context,
                                            contentColor: ProfileTheme.textGrey,
                                            content:
                                                "Are you sure you want to log out?",
                                            confirmButtonColor:
                                                ProfileTheme.secondaryColor,
                                            cancelButtonColor: Colors.black,
                                            confirmText: "Yes",
                                            cancelText: 'No',
                                            onConfirm: () {
                                              profileBloc.add(LogOutEvent(
                                                  signinconfigsno:
                                                      user.signinconfigSno ?? 0,
                                                  status: 0));
                                            },
                                            onCancel: () {},
                                          );
                                        } else if (profileMenus[i]['id'] ==
                                            'faq') {
                                        } else if (profileMenus[i]['id'] ==
                                            'terms') {
                                        } else if (profileMenus[i]['id'] ==
                                            'contact') {
                                        } else if (profileMenus[i]['id'] ==
                                            'setting') {
                                        } else {
                                          print('logout');
                                        }
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            vertical: 15),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Row(
                                                children: [
                                                  Image.asset(
                                                      "${profileMenus[i]['src']}"),
                                                  SizedBox(
                                                    width: 10,
                                                  ),
                                                  AppText(
                                                    text:
                                                        "${profileMenus[i]['name']}",
                                                    fontSize: 14,
                                                    color: HomeTheme.whiteColor,
                                                    fontWeight: FontWeight.normal,
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              color: HomeTheme.textGrey,
                                              size: 14,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ]
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                });
          }),
        ),
      ),
    );
  }
}
