class Prediction {
  List<Suggestions>? suggestions;

  Prediction({this.suggestions});

  Prediction.fromJson(Map<String, dynamic> json) {
    if (json['predictions'] != null) {
      suggestions = <Suggestions>[];
      json['predictions'].forEach((v) {
        suggestions!.add(Suggestions.fromJson(v));
      });
    }
  }
}

class Suggestions {
  String? description;
  String? placeId;

  Suggestions({this.description, this.placeId});

  Suggestions.fromJson(Map<String, dynamic> json) {
    description = json['description'];
    placeId = json['place_id'];
  }
}
