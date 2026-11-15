class WorkingDaysHelper {
  /// Converts a [DateTime] to system day number (1=Sat, 2=Sun, 3=Mon, 4=Tue, 5=Wed, 6=Thu, 7=Fri)
  static int getSystemDayNumber(DateTime date) {
    switch (date.weekday) {
      case DateTime.saturday:
        return 1;
      case DateTime.sunday:
        return 2;
      case DateTime.monday:
        return 3;
      case DateTime.tuesday:
        return 4;
      case DateTime.wednesday:
        return 5;
      case DateTime.thursday:
        return 6;
      case DateTime.friday:
        return 7;
      default:
        return 1;
    }
  }

  /// Returns Arabic day name for system day number
  static String getDayNameBySystemNumber(int systemDayNumber) {
    switch (systemDayNumber) {
      case 1:
        return 'السبت';
      case 2:
        return 'الأحد';
      case 3:
        return 'الاثنين';
      case 4:
        return 'الثلاثاء';
      case 5:
        return 'الأربعاء';
      case 6:
        return 'الخميس';
      case 7:
        return 'الجمعة';
      default:
        return '';
    }
  }

  /// Returns true if the field works on the given [date].
  /// Default to true if workingDays is empty.
  
static bool isFieldWorkingOnDate(
  List<int> workingDays,
  DateTime date,
) {
  if (workingDays.isEmpty) return false;

  final systemDay = getSystemDayNumber(date);
  return workingDays.contains(systemDay);
}

}
