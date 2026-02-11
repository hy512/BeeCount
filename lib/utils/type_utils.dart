

int dateFormatIsoShortDate(DateTime dateTime) {
  return (dateTime.year * 10000)
    + (dateTime.month * 100)
    + dateTime.day;
}

String dateFormatTightDateLongTime(DateTime dateTime) {
  return "" + dateTime.year.toString()
    + dateTime.month.toString()
    + dateTime.day.toString()
    + dateTime.hour.toString()
    + dateTime.minute.toString()
    + dateTime.second.toString();
}

int dateMinIsoShortDate() {
  return 19700101;
}

DateTime dateMinZeroDateTime() {
  return DateTime.utc(1970, 1, 1, 0, 0, 0);
}

bool stringIsBlank(String str) {
  return str.trim().isEmpty;
}