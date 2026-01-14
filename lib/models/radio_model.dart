class RadioModel {
  int? id;
  String? name;
  String? url;

  RadioModel({this.id, this.name, this.url});

  RadioModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    url = json['url'];
  }
}

class RadioResponse {
  List<RadioModel>? radios;
  RadioResponse({this.radios});
  RadioResponse.fromJson(Map<String, dynamic> json) {
    if (json['radios'] != null) {
      radios = <RadioModel>[];
      json['radios'].forEach((v) => radios!.add(RadioModel.fromJson(v)));
    }
  }
}

class ReciterModel {
  int? id;
  String? name;
  List<Moshaf>? moshaf;

  ReciterModel({this.id, this.name, this.moshaf});

  ReciterModel.fromJson(Map<String, dynamic> json) {
    id = int.tryParse(json['id'].toString());
    name = json['name'];
    if (json['moshaf'] != null) {
      moshaf = <Moshaf>[];
      json['moshaf'].forEach((v) => moshaf!.add(Moshaf.fromJson(v)));
    }
  }
}

class Moshaf {
  int? id;
  String? name;
  String? server;
  String? surahList;

  Moshaf({this.id, this.name, this.server, this.surahList});

  Moshaf.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    server = json['server'];
    surahList = json['surah_list'];
  }
}

class ReciterResponse {
  List<ReciterModel>? reciters;
  ReciterResponse({this.reciters});
  ReciterResponse.fromJson(Map<String, dynamic> json) {
    if (json['reciters'] != null) {
      reciters = <ReciterModel>[];
      json['reciters'].forEach((v) => reciters!.add(ReciterModel.fromJson(v)));
    }
  }
}
