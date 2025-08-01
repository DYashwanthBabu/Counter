class CounterModel {
  String label;
  int count;

  CounterModel({required this.label, this.count = 0});

  Map<String, dynamic> toJson() => {
        'label': label,
        'count': count,
      };

  factory CounterModel.fromJson(Map<String, dynamic> json) {
    return CounterModel(
      label: json['label'],
      count: json['count'],
    );
  }
}
