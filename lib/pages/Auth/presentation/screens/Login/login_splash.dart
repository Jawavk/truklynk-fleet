

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../common/widgets/text_widget.dart';
import '../../../../../services/token_service.dart';
import '../../../../BottomBar/presentation/screens/bottombar.dart';

import '../../../../Home/presentation/constants/home_theme.dart';
import '../../../data/models/auth_model.dart';

class LoginSplash extends StatefulWidget {
  const LoginSplash({super.key});

  @override
  State<LoginSplash> createState() => _LoginSplashState();
}

class _LoginSplashState extends State<LoginSplash> {
  TokenService tokenService = TokenService();
  Future<Createuser?>? _userFuture;

  @override
  void initState() {
    super.initState();
    _userFuture = _getUserDetails();
  }

  Future<Createuser?> _getUserDetails() async {
    return await tokenService.getUser();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: Stack(
          children: <Widget>[
            Positioned.fill(
              child: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.5,
                  width: double.infinity,
                  child: Image.asset(
                    'assets/images/Background.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Column(
                children: [
                  Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.all(16.0),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 204,
                      height: 54,
                    ),
                  ),
                  AppText(
                    text: "Vehicle Manager",
                    fontSize: 20,
                    color: Colors.white,
                  ),
                  AppText(
                    text: "Manage your fleet securely and efficiently",
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 50.0),
                    child: AppText(
                      text: "8-digit alpha-numeric",
                      fontSize: 20,
                      color: Colors.white,
                    ),
                  ),
                  IntrinsicWidth(
                    child: FutureBuilder<Createuser?>(
                      future: _userFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return CircularProgressIndicator(); // Show a loading indicator
                        } else if (snapshot.hasError) {
                          return AppText(text: "Error", fontSize: 14, color: HomeTheme.blackColor); // Handle error
                        } else if (snapshot.hasData) {
                          return Container(
                            margin: EdgeInsets.only(top: 10),
                            padding: EdgeInsets.symmetric(vertical: 12.0, horizontal: 14.0),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.all(Radius.circular(10.0)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Flexible(
                                  child: AppText(
                                    text: snapshot.data?.vehicleCode ?? "No Code", // Display the vehicleCode
                                    fontSize: 12,
                                    color: HomeTheme.blackColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(width: 10),
                                GestureDetector(
                                  onTap: () {
                                    Clipboard.setData(ClipboardData(text: snapshot.data?.vehicleCode ?? "No Code"));
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text("Copied to clipboard")),
                                    );
                                  },
                                  child: Icon(
                                    Icons.copy,
                                    color: HomeTheme.blackColor,
                                    size: 16,
                                  ),
                                ),
                              ],
                            ),
                          );
                        } else {
                          return AppText(text: "No Code", fontSize: 14, color: HomeTheme.blackColor); // Fallback
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: Colors.transparent,
                padding: const EdgeInsets.all(16.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BottomBar(), // Pass the vehicleCode
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HomeTheme.whiteColor,
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppText(
                        fontSize: 16,
                        text: 'SUBMIT',
                        color: Colors.black,
                      ),
                      SizedBox(width: 10),
                      Icon(Icons.arrow_forward, color: HomeTheme.blackColor),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
