class PrayerTimesResponse {
  int? code;
  String? status;
  Data? data;

  PrayerTimesResponse({this.code, this.status, this.data});

  PrayerTimesResponse.fromJson(Map<String, dynamic> json) {
    code = json['code'];
    status = json['status'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }
}

class Data {
  Timings? timings;
  Date? date;

  Data({this.timings, this.date});

  Data.fromJson(Map<String, dynamic> json) {
    timings =
        json['timings'] != null ? Timings.fromJson(json['timings']) : null;
    date = json['date'] != null ? Date.fromJson(json['date']) : null;
  }
}

class Timings {
  String? fajr;
  String? sunrise;
  String? dhuhr;
  String? asr;
  String? maghrib;
  String? isha;

  Timings(
      {this.fajr, this.sunrise, this.dhuhr, this.asr, this.maghrib, this.isha});

  Timings.fromJson(Map<String, dynamic> json) {
    fajr = json['Fajr'];
    sunrise = json['Sunrise'];
    dhuhr = json['Dhuhr'];
    asr = json['Asr'];
    maghrib = json['Maghrib'];
    isha = json['Isha'];
  }
}

class Date {
  String? readable;
  Hijri? hijri;
  Gregorian? gregorian;

  Date({this.readable, this.hijri, this.gregorian});

  Date.fromJson(Map<String, dynamic> json) {
    readable = json['readable'];
    hijri = json['hijri'] != null ? Hijri.fromJson(json['hijri']) : null;
    gregorian = json['gregorian'] != null
        ? Gregorian.fromJson(json['gregorian'])
        : null;
  }
}

class Hijri {
  String? date;
  String? day;
  WeekdayAr? weekday;
  MonthAr? month;
  String? year;

  Hijri({this.date, this.day, this.weekday, this.month, this.year});

  Hijri.fromJson(Map<String, dynamic> json) {
    date = json['date'];
    day = json['day'];
    weekday = json['weekday'] != null
        ? WeekdayAr.fromJson(json['weekday'])
        : null;
    month = json['month'] != null ? MonthAr.fromJson(json['month']) : null;
    year = json['year'];
  }
}

class WeekdayAr {
  String? en;
  String? ar;

  WeekdayAr({this.en, this.ar});

  WeekdayAr.fromJson(Map<String, dynamic> json) {
    en = json['en'];
    ar = json['ar'];
  }
}

class MonthAr {
  int? number;
  String? en;
  String? ar;

  MonthAr({this.number, this.en, this.ar});

  MonthAr.fromJson(Map<String, dynamic> json) {
    number = json['number'];
    en = json['en'];
    ar = json['ar'];
  }
}

class Gregorian {
  String? date;
  String? day;
  WeekdayEn? weekday;
  MonthEn? month;
  String? year;

  Gregorian({this.date, this.day, this.weekday, this.month, this.year});

  Gregorian.fromJson(Map<String, dynamic> json) {
    date = json['date'];
    day = json['day'];
    weekday = json['weekday'] != null
        ? WeekdayEn.fromJson(json['weekday'])
        : null;
    month = json['month'] != null ? MonthEn.fromJson(json['month']) : null;
    year = json['year'];
  }
}

class WeekdayEn {
  String? en;

  WeekdayEn({this.en});

  WeekdayEn.fromJson(Map<String, dynamic> json) {
    en = json['en'];
  }
}

class MonthEn {
  int? number;
  String? en;

  MonthEn({this.number, this.en});

  MonthEn.fromJson(Map<String, dynamic> json) {
    number = json['number'];
    en = json['en'];
  }
}
