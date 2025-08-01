import '../models/counter_model.dart';

String buildShareText(List<CounterModel> counters, String heading) {
  final buffer = StringBuffer();
  int total = 0;

  buffer.writeln('*$heading*');

  for (var c in counters) {
    buffer.writeln("- ${c.label}: ${c.count}");
    total += c.count;
  }

  buffer.writeln("*Total: $total*");

  return buffer.toString();
}
