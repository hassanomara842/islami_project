import 'package:eslamy/app_assets.dart';
import 'package:eslamy/app_colors.dart';
import 'package:eslamy/hadeth_tab.dart';
import 'package:eslamy/quran_tab.dart';
import 'package:eslamy/radio_tab.dart';
import 'package:eslamy/sebha_tab.dart';
import 'package:eslamy/time_tab.dart';
import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  static const String routeName = 'home';

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final List<Widget> _tabs = [
    const QuranTab(),
    const HadethTab(),
    const SebhaTab(),
    const RadioTab(),
    const TimeTab(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Image.asset(
          AppAssets.background,
          fit: BoxFit.fill,
          width: double.infinity,
          height: double.infinity,
        ),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: _tabs[_selectedIndex],
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _onItemTapped,
            items: [
              BottomNavigationBarItem(
                icon: const ImageIcon(AssetImage(AppAssets.icQuran1)),
                label: 'Quran',
                activeIcon: _buildActiveIcon(AppAssets.icQuran),
              ),
              BottomNavigationBarItem(
                icon: const ImageIcon(AssetImage(AppAssets.icHadeth)),
                label: 'Hadeth',
                activeIcon: _buildActiveIcon(AppAssets.icHadeth),
              ),
              BottomNavigationBarItem(
                icon: const ImageIcon(AssetImage(AppAssets.icSebha)),
                label: 'Sebha',
                activeIcon: _buildActiveIcon(AppAssets.icSebha),
              ),
              BottomNavigationBarItem(
                icon: const ImageIcon(AssetImage(AppAssets.icRadio)),
                label: 'Radio',
                activeIcon: _buildActiveIcon(AppAssets.icRadio),
              ),
              BottomNavigationBarItem(
                icon: const ImageIcon(AssetImage(AppAssets.icTime)),
                label: 'Time',
                activeIcon: _buildActiveIcon(AppAssets.icTime),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActiveIcon(String imagePath) {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Image.asset(AppAssets.sectangle, width: 60,),
        Image.asset(imagePath, color: AppColors.white, width: 40, height: 40,),
      ],
    );
  }
}
