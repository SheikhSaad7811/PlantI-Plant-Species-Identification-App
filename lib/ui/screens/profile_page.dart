import 'package:flutter/material.dart';
import 'package:leafspec/constants.dart';
import 'package:leafspec/models/user.dart';
import 'package:leafspec/services/user_store.dart';
import 'package:leafspec/ui/screens/faq_page.dart';
import 'package:leafspec/ui/screens/settings_page.dart';
import 'package:leafspec/ui/screens/signin_page.dart';
import 'package:leafspec/ui/screens/user_info_page.dart';
import 'package:leafspec/ui/screens/widgets/logout_dialog.dart';
import 'package:leafspec/ui/screens/widgets/profile_widget.dart';
import 'package:page_transition/page_transition.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfileState();
}

class _ProfileState extends State<ProfilePage> {
  User user = UserStore().getUser();
  // This page is read-only now; user is loaded from UserStore

  void showLogoutDialog(BuildContext context) async {
    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (context) => const LogoutConfirmationDialog(),
    );

    if (shouldLogout == true) {
      Navigator.pushReplacement(
          context,
          PageTransition(
              child: const SignIn(), type: PageTransitionType.rightToLeft));
    }
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    return Scaffold(
        body: SingleChildScrollView(
      child: Container(
        padding: const EdgeInsets.all(16),
        height: size.height,
        width: size.width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Constants.primaryColor.withOpacity(.5),
                  width: 5.0,
                ),
              ),
              child: const CircleAvatar(
                radius: 60,
                backgroundImage: ExactAssetImage('assets/images/profile.jpg'),
              ),
            ),
            const SizedBox(
              height: 30,
            ),
            SizedBox(
              height: size.height * .7,
              width: size.width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                          context,
                          PageTransition(
                              child: const UserInfoPage(),
                              type: PageTransitionType.rightToLeft));
                    },
                    child: ProfileWidget(
                      icon: Icons.person,
                      title: 'My Profile',
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                          context,
                          PageTransition(
                              child: const SettingsPage(),
                              type: PageTransitionType.rightToLeft));
                    },
                    child: ProfileWidget(
                      icon: Icons.settings,
                      title: 'Settings',
                    ),
                  ),
                  // ProfileWidget(
                  //   icon: Icons.notifications,
                  //   title: 'Notifications',
                  // ),
                  GestureDetector(
                    onTap: () {
                      Navigator.push(
                          context,
                          PageTransition(
                              child: const FAQPage(),
                              type: PageTransitionType.rightToLeft));
                    },
                    child: ProfileWidget(
                      icon: Icons.chat,
                      title: 'FAQs',
                    ),
                  ),
                  // ProfileWidget(
                  //   icon: Icons.share,
                  //   title: 'Share',
                  // ),
                  GestureDetector(
                    onTap: () {
                      showLogoutDialog(context);
                    },
                    child: ProfileWidget(
                      icon: Icons.logout,
                      title: 'Log Out',
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ));
  }
}
