enum MyTravelMode { driving, walking, bicycling }

extension MyTravelModeX on MyTravelMode {
  String get value {
    switch (this) {
      case MyTravelMode.driving:
        return "driving";
      case MyTravelMode.walking:
        return "walking";
      case MyTravelMode.bicycling:
        return "bicycling";
    }
  }

  String get label {
    switch (this) {
      case MyTravelMode.driving:
        return "Xe hơi";
      case MyTravelMode.walking:
        return "Đi bộ";
      case MyTravelMode.bicycling:
        return "Xe đạp";
    }
  }
}