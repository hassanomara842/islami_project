import 'dart:convert';
import 'package:eslamy/app_assets.dart';
import 'package:eslamy/app_colors.dart';
import 'package:eslamy/model/quran_resources.dart';
import 'package:eslamy/sura_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SuraData {
  final String englishName;
  final String arabicName;
  final String verseCount;
  final int index;

  SuraData({required this.englishName, required this.arabicName, required this.verseCount, required this.index});

  Map<String, dynamic> toJson() => {
    'englishName': englishName,
    'arabicName': arabicName,
    'verseCount': verseCount,
    'index': index,
  };

  factory SuraData.fromJson(Map<String, dynamic> json) => SuraData(
    englishName: json['englishName'],
    arabicName: json['arabicName'],
    verseCount: json['verseCount'],
    index: json['index'],
  );
}

class QuranTab extends StatefulWidget {
  const QuranTab({super.key});

  @override
  State<QuranTab> createState() => _QuranTabState();
}

class _QuranTabState extends State<QuranTab> {
  List<SuraData> allSuras = [];
  List<SuraData> filteredSuras = [];
  List<SuraData> recentSuras = [];
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    allSuras = List.generate(
      QuranResources.arabicQuranList.length,
      (index) => SuraData(
        arabicName: QuranResources.arabicQuranList[index],
        englishName: QuranResources.englishQuranSurahList[index],
        verseCount: QuranResources.versesList[index],
        index: index,
      ),
    );
    filteredSuras = allSuras;
    _loadRecentSuras();
  }

  void _loadRecentSuras() async {
    final prefs = await SharedPreferences.getInstance();
    final String? recentData = prefs.getString('recent_suras');
    if (recentData != null) {
      final List<dynamic> decodedData = jsonDecode(recentData);
      setState(() {
        recentSuras = decodedData.map((item) => SuraData.fromJson(item)).toList();
      });
    }
  }

  void _saveRecentSura(SuraData sura) async {
    final prefs = await SharedPreferences.getInstance();
    recentSuras.removeWhere((item) => item.index == sura.index);
    recentSuras.insert(0, sura);
    
    if (recentSuras.length > 5) {
      recentSuras.removeLast();
    }

    final String encodedData = jsonEncode(recentSuras.map((sura) => sura.toJson()).toList());
    await prefs.setString('recent_suras', encodedData);
    setState(() {});
  }

  void filterSuras(String query) {
    setState(() {
      searchQuery = query;
      if (query.isEmpty) {
        filteredSuras = allSuras;
      } else {
        filteredSuras = allSuras.where((sura) {
          return sura.englishName.toLowerCase().contains(query.toLowerCase()) ||
              sura.arabicName.contains(query);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Column(
              children: [
                const SizedBox(height: 40),
                Image.asset(
                  AppAssets.header,
                  height: 150,
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: TextField(
                    onChanged: (value) {
                      filterSuras(value);
                    },
                    style: const TextStyle(color: AppColors.white),
                    decoration: InputDecoration(
                      hintText: 'Sura Name',
                      hintStyle: const TextStyle(color: AppColors.white54),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Image.asset(
                          AppAssets.quranSearchIcon,
                          width: 24,
                          height: 24,
                        ),
                      ),
                      filled: true,
                      fillColor: AppColors.background.withAlpha(128),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25.0),
                        borderSide: const BorderSide(color: AppColors.primary, width: 1.0),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(25.0),
                        borderSide: const BorderSide(color: AppColors.primary, width: 2.0),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (searchQuery.isEmpty && recentSuras.isNotEmpty) ...[
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.only(left: 16.0),
              child: Text(
                'Most Recently',
                style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 150,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: recentSuras.length,
                itemBuilder: (context, index) {
                  return InkWell(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        SouraDetailsScreen.routeName,
                        arguments: {
                          'suraName': recentSuras[index].englishName,
                          'suraNameArabic': recentSuras[index].arabicName,
                          'suraIndex': recentSuras[index].index + 1,
                        },
                      ).then((_) => _loadRecentSuras());
                    },
                    child: _buildRecentCard(
                      recentSuras[index].englishName,
                      recentSuras[index].arabicName,
                      '${recentSuras[index].verseCount} Verses',
                    ),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.only(left: 16.0),
            child: Text(
              'Suras List',
              style: TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: filteredSuras.length,
            separatorBuilder: (context, index) => const Divider(color: AppColors.primary, indent: 20, endIndent: 20, thickness: 1),
            itemBuilder: (context, index) {
              return InkWell(
                onTap: () {
                  _saveRecentSura(filteredSuras[index]);
                  Navigator.pushNamed(
                    context,
                    SouraDetailsScreen.routeName,
                    arguments: {
                      'suraName': filteredSuras[index].englishName,
                      'suraNameArabic': filteredSuras[index].arabicName,
                      'suraIndex': filteredSuras[index].index + 1,
                    },
                  ).then((_) => _loadRecentSuras());
                },
                child: _buildSuraItem(filteredSuras[index], filteredSuras[index].index + 1),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSuraItem(SuraData sura, int number) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
      child: Row(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              Image.asset(
                AppAssets.suraNumberFrame,
                width: 50,
                height: 50,
              ),
              Text(
                '$number',
                style: const TextStyle(color: AppColors.white, fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(sura.englishName, style: const TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w500)),
              Text('${sura.verseCount} Verses', style: const TextStyle(color: AppColors.white70, fontSize: 14)),
            ],
          ),
          const Spacer(),
          Text(sura.arabicName, style: const TextStyle(color: AppColors.white, fontSize: 20, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildRecentCard(String title, String arabicTitle, String verseCount) {
    return Container(
      width: 280,
      margin: const EdgeInsets.only(left: 16),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Stack(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Image.asset(
              AppAssets.mostRecent,
              fit: BoxFit.contain,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.black)),
                Text(arabicTitle, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.black)),
                const SizedBox(height: 10),
                Text(verseCount, style: const TextStyle(fontSize: 16, color: AppColors.black)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
