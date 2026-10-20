import 'package:sela/domain/parsing/parse_context.dart';
import 'package:sela/domain/parsing/parse_result.dart';
import 'package:sela/domain/services/ai_service.dart';
import 'package:sela/domain/services/timetable_file_picker.dart';

/// Returns [html] instead of opening the platform picker (null = cancel).
class FakeTimetableFilePicker implements TimetableFilePicker {
  FakeTimetableFilePicker(this.html);

  String? html;
  int calls = 0;

  @override
  Future<String?> pickHtml() async {
    calls++;
    return html;
  }
}

/// An [AiService] whose answer the test sets (or makes throw).
class FakeAiService implements AiService {
  FakeAiService({this.result, this.error, this.available = true});

  ParseResult? result;
  Object? error;
  bool available;
  final calls = <String>[];

  @override
  bool get isAvailable => available;

  @override
  Future<ParseResult?> parse(String text, ParseContext ctx) async {
    calls.add(text);
    if (error case final e?) throw e;
    return result;
  }

  @override
  Future<List<String>> interpretRules(String markdown) async => const [];
}
