import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:eslamy/app_assets.dart';
import 'package:eslamy/app_colors.dart';
import 'package:eslamy/model/quran_resources.dart';
import 'package:eslamy/models/radio_model.dart';
import 'package:eslamy/models/reciter_model.dart' as reciter_model;

class RadioTab extends StatefulWidget {
  const RadioTab({super.key});

  @override
  State<RadioTab> createState() => _RadioTabState();
}

class _RadioTabState extends State<RadioTab> {
  int selectedToggle = 0;
  late AudioPlayer audioPlayer;
  int? playingIndex;
  String? playingSuraName;
  bool isMuted = false;

  late Future<List<RadioModel>> radiosFuture;
  late Future<List<reciter_model.Reciter>> recitersFuture;

  List<reciter_model.Reciter> allReciters = [];
  List<reciter_model.Reciter> filteredReciters = [];
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    audioPlayer = AudioPlayer();
    radiosFuture = getRadios();
    recitersFuture = getReciters();
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    searchController.dispose();
    super.dispose();
  }

  Future<List<RadioModel>> getRadios() async {
    var response = await http.get(Uri.parse("https://www.mp3quran.net/api/v3/radios?language=ar"));
    if (response.statusCode == 200) {
      var data = jsonDecode(response.body);
      RadioResponse radioResponse = RadioResponse.fromJson(data);
      return radioResponse.radios ?? [];
    }
    throw Exception("Failed to load radios");
  }

  Future<List<reciter_model.Reciter>> getReciters() async {
    final String response = await rootBundle.loadString('assets/reciters.txt');
    final data = jsonDecode(response);
    reciter_model.ReciterResponse reciterResponse = reciter_model.ReciterResponse.fromJson(data);
    allReciters = reciterResponse.reciters ?? [];
    filteredReciters = allReciters;
    return allReciters;
  }

  void filterReciters(String query) {
    setState(() {
      filteredReciters = allReciters.where((reciter) => reciter.name!.toLowerCase().contains(query.toLowerCase())).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    var size = MediaQuery.of(context).size;
    return Container(
      decoration: const BoxDecoration(image: DecorationImage(image: AssetImage(AppAssets.radioBackground), fit: BoxFit.fill)),
      child: Column(
        children: [
          const SizedBox(height: 40),
          Image.asset(AppAssets.header, height: size.height * 0.15),
          const SizedBox(height: 10),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(color: Colors.black.withValues(alpha: 0.6), borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                Expanded(child: toggleButton("Radio", 0)),
                Expanded(child: toggleButton("Reciters", 1)),
              ],
            ),
          ),
          const SizedBox(height: 15),
          if (selectedToggle == 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: TextField(
                controller: searchController,
                onChanged: filterReciters,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: "Search for a reciter...",
                  hintStyle: const TextStyle(color: Colors.white70),
                  prefixIcon: const Icon(Icons.search, color: AppColors.primary),
                  filled: true,
                  fillColor: Colors.black.withValues(alpha: 0.4),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
              ),
            ),
          Expanded(
            child: IndexedStack(
              index: selectedToggle,
              children: [
                buildRadioList(),
                buildReciterList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildRadioList() {
    return FutureBuilder<List<RadioModel>>(
      future: radiosFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        var radios = snapshot.data ?? [];
        return ListView.builder(
          key: const PageStorageKey('radio_list'),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: radios.length,
          itemBuilder: (context, index) => itemContainer(radios[index].name ?? "", radios[index].url ?? "", index, 0),
        );
      },
    );
  }

  Widget buildReciterList() {
    return FutureBuilder<List<reciter_model.Reciter>>(
      future: recitersFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
        return ListView.builder(
          key: const PageStorageKey('reciter_list'),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: filteredReciters.length,
          itemBuilder: (context, index) {
            var reciter = filteredReciters[index];
            return GestureDetector(
              onTap: () => showSurasSheet(reciter, index),
              child: itemContainer(reciter.name ?? "", "", index, 1, isReciter: true),
            );
          },
        );
      },
    );
  }

  void showSurasSheet(reciter_model.Reciter reciter, int reciterIndex) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(15.0),
              child: Text("اختر سورة - ${reciter.name}", style: const TextStyle(color: AppColors.primary, fontSize: 20, fontWeight: FontWeight.bold)),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: 114,
                itemBuilder: (context, index) {
                  String suraNum = (index + 1).toString().padLeft(3, '0');
                  String url = "${reciter.moshaf![0].server}$suraNum.mp3";
                  return ListTile(
                    title: Text(QuranResources.arabicQuranList[index], style: const TextStyle(color: Colors.white)),
                    leading: CircleAvatar(backgroundColor: AppColors.primary, child: Text("${index + 1}", style: const TextStyle(color: Colors.black))),
                    onTap: () {
                      Navigator.pop(context);
                      playAudio(url, index, reciterIndex, 1, QuranResources.arabicQuranList[index]);
                    },
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void playAudio(String url, int index, int parentIndex, int typeIndex, String? sName) async {
    await audioPlayer.play(UrlSource(url));
    setState(() {
      playingIndex = parentIndex + (typeIndex * 10000);
      playingSuraName = sName;
    });
  }

  Widget toggleButton(String title, int index) {
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedToggle = index;
          playingIndex = null;
          playingSuraName = null;
          audioPlayer.stop();
          if (index == 0) searchController.clear();
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(color: selectedToggle == index ? AppColors.primary : Colors.transparent, borderRadius: BorderRadius.circular(12)),
        child: Text(title, textAlign: TextAlign.center, style: TextStyle(color: selectedToggle == index ? Colors.black : Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ),
    );
  }

  Widget itemContainer(String name, String url, int index, int typeIndex, {bool isReciter = false}) {
    bool isPlaying = playingIndex == (index + (typeIndex * 10000));
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      height: 135,
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(20)),
      child: Stack(
        children: [
          Positioned(bottom: 0, left: 0, right: 0, child: Opacity(opacity: index % 2 == 0 ? 0.3 : 0.2, child: index % 2 == 0 ? Image.asset(AppAssets.hadethFooter, fit: BoxFit.cover, height: 90) : buildWaveform())),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(name, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black)),
              if (isPlaying && playingSuraName != null) Text("جاري تشغيل: $playingSuraName", style: const TextStyle(fontSize: 14, color: Colors.black54)),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () async {
                      if (isReciter) {
                        showSurasSheet(filteredReciters[index], index);
                      } else {
                        if (isPlaying) {
                          await audioPlayer.pause();
                          setState(() => playingIndex = null);
                        } else {
                          playAudio(url, index, index, 0, null);
                        }
                      }
                    },
                    icon: Icon(isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.black, size: 45),
                  ),
                  IconButton(
                    onPressed: () {
                      setState(() {
                        isMuted = !isMuted;
                        audioPlayer.setVolume(isMuted ? 0 : 1);
                      });
                    },
                    icon: Icon(isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded, color: Colors.black, size: 35),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildWaveform() {
    return SizedBox(
      height: 60,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(40, (i) => Container(width: 2, height: (15 + (i % 5 * 10) + (i % 3 * 5)).toDouble(), decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(5)))),
      ),
    );
  }
}
