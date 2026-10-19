/// Lets the user pick a timetable HTML file. Behind an interface so tests
/// can return a fixture instead of opening the platform picker.
abstract interface class TimetableFilePicker {
  /// The picked file's text, or null when the user cancelled.
  Future<String?> pickHtml();
}
