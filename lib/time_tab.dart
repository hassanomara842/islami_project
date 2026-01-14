import 'dart:convert';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:eslamy/azkar_details_screen.dart';
import 'package:eslamy/models/prayer_times_model.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:eslamy/app_assets.dart';
import 'package:eslamy/app_colors.dart';
import 'package:eslamy/app_styles.dart';

class TimeTab extends StatefulWidget {
  const TimeTab({super.key});

  @override
  State<TimeTab> createState() => _TimeTabState();
}

class _TimeTabState extends State<TimeTab> {
  int _currentIndex = 0;
  bool isMuted = false;
  PrayerTimesResponse? prayerData;

  final List<Map<String, String>> azkarItems = [
    {"title": "أذكار الصباح", "image": AppAssets.azkarCamera},
    {"title": "أذكار المساء", "image": AppAssets.azkarBell},
    {"title": "أذكار بعد الصلاة", "image": AppAssets.azkarFlag},
    {"title": "تسابيح", "image": AppAssets.azkarCloud},
    {"title": "أذكار النوم", "image": AppAssets.azkarComment},
    {"title": "أذكار الاستيقاظ", "image": AppAssets.azkarCalendar},
    {"title": "أدعية قرآنية", "image": AppAssets.azkarBookmark},
    {"title": "أدعية الأنبياء", "image": AppAssets.azkarCompass},
  ];

  @override
  void initState() {
    super.initState();
    getPrayerTimes();
  }

  Future<void> getPrayerTimes() async {
    var response = await http.get(Uri.parse("https://api.aladhan.com/v1/timingsByCity?city=Cairo&country=Egypt&method=8"));
    if (response.statusCode == 200) {
      setState(() {
        prayerData = PrayerTimesResponse.fromJson(jsonDecode(response.body));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    if (prayerData == null) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    var timings = prayerData!.data!.timings!;
    var hijri = prayerData!.data!.date!.hijri!;
    var gregorian = prayerData!.data!.date!.gregorian!;

    List<String> pNames = ["Fajr", "Sunrise", "Dhuhr", "Asr", "Maghrib", "Isha"];
    List<String> pTimes = [timings.fajr!, timings.sunrise!, timings.dhuhr!, timings.asr!, timings.maghrib!, timings.isha!];

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        image: DecorationImage(image: AssetImage(AppAssets.timeBackground), fit: BoxFit.fill),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          Center(child: Image.asset(AppAssets.header, height: size.height * 0.12)),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(color: AppColors.brown.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(40)),
                  ),
                ),
                Image.asset(AppAssets.timeCard, width: double.infinity, fit: BoxFit.fitWidth),
                Positioned.fill(
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(children: [Text("${gregorian.day} ${gregorian.month!.en!.substring(0, 3)},", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)), Text(gregorian.year!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))]),
                            Column(children: [Text("Pray Time", style: AppStyles.prayerLabelStyle.copyWith(fontSize: 13)), Text(gregorian.weekday!.en!, style: AppStyles.prayerDayNameStyle.copyWith(fontSize: 15))]),
                            Column(children: [Text("${hijri.day} ${hijri.month!.en!.substring(0, 3)},", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11)), Text(hijri.year!, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))]),
                          ],
                        ),
                      ),
                      const SizedBox(height: 5),
                      CarouselSlider.builder(
                        itemCount: pNames.length,
                        options: CarouselOptions(
                          height: 130,
                          viewportFraction: 0.32,
                          initialPage: _currentIndex,
                          enlargeCenterPage: true,
                          enlargeStrategy: CenterPageEnlargeStrategy.scale,
                          onPageChanged: (index, reason) => setState(() => _currentIndex = index),
                        ),
                        itemBuilder: (context, index, realIndex) {
                          bool isSelected = _currentIndex == index;
                          return Stack(
                            alignment: Alignment.center,
                            children: [
                              Image.asset(AppAssets.prayerCard, fit: BoxFit.contain, color: isSelected ? null : Colors.black.withValues(alpha: 0.2), colorBlendMode: isSelected ? null : BlendMode.dstIn),
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(pNames[index].toUpperCase(), style: AppStyles.prayerCardNameStyle.copyWith(color: isSelected ? Colors.white : Colors.black)),
                                  Text(pTimes[index], style: AppStyles.prayerCardTimeStyle.copyWith(color: isSelected ? Colors.white : Colors.black, fontSize: 22)),
                                  Text(index == 0 ? "AM" : "PM", style: AppStyles.prayerCardAmPmStyle.copyWith(color: isSelected ? Colors.white : Colors.black)),
                                ],
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 5),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(width: 40),
                            Expanded(child: Text("Next Pray - ${pTimes[(_currentIndex + 1) % pNames.length]}", textAlign: TextAlign.center, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold))),
                            GestureDetector(onTap: () => setState(() => isMuted = !isMuted), child: Icon(isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded, size: 22)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Azkar", style: AppStyles.sectionTitleStyle),
                Text("See All", style: AppStyles.seeAllTextStyle),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: azkarItems.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: const EdgeInsets.only(right: 15),
                  child: GestureDetector(
                    onTap: () => Navigator.pushNamed(context, AzkarDetailsScreen.routeName, arguments: {"title": azkarItems[index]["title"]!}),
                    child: buildAzkarCard(azkarItems[index]["title"]!, azkarItems[index]["image"]!),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget buildAzkarCard(String title, String imagePath) {
    return Container(
      width: 180,
      decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(25), border: Border.all(color: AppColors.primary, width: 1.5)),
      child: Column(
        children: [
          Expanded(flex: 3, child: Padding(padding: const EdgeInsets.only(top: 10, left: 10, right: 10), child: Image.asset(imagePath, fit: BoxFit.contain, errorBuilder: (context, error, stackTrace) => const Icon(Icons.wb_sunny_outlined, color: AppColors.primary, size: 60)))),
          Expanded(flex: 1, child: Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: Text(title, textAlign: TextAlign.center, style: AppStyles.azkarCardTitleStyle, maxLines: 1, overflow: TextOverflow.ellipsis)))),
        ],
      ),
    );
  }
}
