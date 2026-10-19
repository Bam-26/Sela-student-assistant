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
