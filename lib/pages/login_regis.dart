import 'package:flutter/material.dart';
import 'package:foodhero/pages/api/ApiClient.dart';
import 'package:foodhero/pages/login.dart';
import 'package:foodhero/pages/register.dart';
import 'package:foodhero/pages/registerold.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:foodhero/theme.dart';
import 'package:foodhero/fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

class login_regis extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightGreenBackground,
      appBar: AppBar(
        backgroundColor: AppTheme.lightGreenBackground,
        toolbarHeight: 90,
        centerTitle: true,
        title: Text(
          "Food Hero",
          style: FontsTheme.mouseMemoirs_64Black(),
        ),
        automaticallyImplyLeading: false, //hide back button
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final screenHeight =
              constraints.maxHeight < 560 ? 560.0 : constraints.maxHeight;
          final panelHeight =
              screenHeight * 0.58 < 436 ? screenHeight * 0.58 : 436.0;
          final screenWidth = constraints.maxWidth;

          return SizedBox(
            width: screenWidth,
            height: screenHeight,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/AllFoodsdecoration.png',
                  fit: BoxFit.cover,
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: SizedBox(
                      width: screenWidth < 600 ? screenWidth * 0.36 : 430,
                      child: Image.asset(
                        'assets/images/FoodHeroLogo.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: panelHeight,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: AppTheme.softBlue,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(30),
                        topRight: Radius.circular(30),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 10,
                  height: panelHeight - 10,
                  child: Image.asset(
                    'assets/images/Superfoodhero&background.png',
                    fit: BoxFit.contain,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: panelHeight * 0.34,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => LoginScreen()),
                          );
                        },
                        child: Container(
                          width: screenWidth < 500 ? screenWidth * 0.55 : 250,
                          height: 55,
                          decoration: BoxDecoration(
                            border: Border.all(color: AppTheme.greenMainTheme),
                            borderRadius: BorderRadius.circular(40),
                            color: AppTheme.softGreen,
                          ),
                          padding: const EdgeInsets.all(10),
                          child: Center(
                            child:
                                Text('Log in', style: FontsTheme.hindBold_30()),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (context) => RegisterScreen()),
                          );
                        },
                        child: Container(
                          width: screenWidth < 500 ? screenWidth * 0.72 : 320,
                          height: 55,
                          decoration: BoxDecoration(
                            border: Border.all(color: AppTheme.greenMainTheme),
                            borderRadius: BorderRadius.circular(40),
                            color: const Color(0xFF3667BB),
                          ),
                          padding: const EdgeInsets.all(10),
                          child: Center(
                            child: Text(
                              'Create Account',
                              style: FontsTheme.hindBold_30()
                                  .copyWith(color: Colors.white),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
