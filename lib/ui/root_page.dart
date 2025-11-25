import 'package:animated_bottom_navigation_bar/animated_bottom_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:leafspec/constants.dart';
import 'package:leafspec/models/plants.dart';
import 'package:leafspec/models/species.dart';
import 'package:leafspec/services/species_services.dart';
import 'package:leafspec/ui/scan_page.dart';
import 'package:leafspec/ui/screens/search_page.dart';
import 'package:leafspec/ui/screens/favorite_page.dart';
import 'package:leafspec/ui/screens/home_page.dart';
import 'package:leafspec/ui/screens/profile_page.dart';
import 'package:page_transition/page_transition.dart';

class RootPage extends StatefulWidget {
  const RootPage({super.key});

  @override
  State<RootPage> createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  List<Species> speciesList = [];
  List<Species> recommendedSpecies = [];
  List<Species> limitedSpeciesList = [];
  @override
  void initState() {
    super.initState();

    setState(() {
      SpeciesStore().isLoading = true;
    });

    SpeciesStore().loadSpecies().then((_) {
      setState(() {
        speciesList = SpeciesStore().speciesData;
        recommendedSpecies = SpeciesStore().recommendedSpecies;
        limitedSpeciesList = SpeciesStore().limitedSpeciesList;
      });
    });
  }

  List<Species> favorites = [];
  List<Plant> myCart = [];

  int _bottomNavIndex = 0;

  //List of the pages
  List<Widget> _widgetOptions() {
    return [
      HomePage(
        speciesList: speciesList,
        recommendedSpecies: recommendedSpecies,
        limitedSpeciesList: limitedSpeciesList,
      ),
      FavoritePage(
        favoritedPlants: favorites,
      ),
      SearchPage(
        speciesList: speciesList,
      ),
      const ProfilePage(),
    ];
  }

  //List of the pages icons
  List<IconData> iconList = [
    Icons.home,
    Icons.favorite,
    Icons.search,
    Icons.person,
  ];

  //List of the pages titles
  List<String> titleList = [
    'Home',
    'Favorite',
    'Search',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              titleList[_bottomNavIndex],
              style: TextStyle(
                color: Constants.blackColor,
                fontWeight: FontWeight.w500,
                fontSize: 24,
              ),
            ),
            // Notification icon commented out
            // Icon(
            //  Icons.notifications,
            // color: Constants.blackColor,
            //  size: 30.0,
            // )
          ],
        ),
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0.0,
      ),
      body: IndexedStack(
        index: _bottomNavIndex,
        children: _widgetOptions(),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
              context,
              PageTransition(
                  child: const ScanPage(),
                  type: PageTransitionType.bottomToTop));
        },
        backgroundColor: Constants.primaryColor,
        child: Image.asset(
          'assets/images/code-scan-two.png',
          height: 30.0,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: AnimatedBottomNavigationBar(
          splashColor: Constants.primaryColor,
          activeColor: Constants.primaryColor,
          inactiveColor: Colors.black.withOpacity(.5),
          icons: iconList,
          activeIndex: _bottomNavIndex,
          gapLocation: GapLocation.center,
          notchSmoothness: NotchSmoothness.softEdge,
          onTap: (index) {
            setState(() {
              _bottomNavIndex = index;
              final List<Species> favoritedPlants =
                  Species.getFavoritedPlants();
              final List<Plant> addedToCartPlants = Plant.addedToCartPlants();

              favorites = favoritedPlants;
              myCart = addedToCartPlants.toSet().toList();
            });
          }),
    );
  }
}
