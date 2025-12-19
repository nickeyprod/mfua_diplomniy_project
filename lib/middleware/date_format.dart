
String createDate(DateTime? d) {
  var date = "${d?.day}/${d?.month.toString().length == 1 ? "0${d?.month}" : "${d?.month}"}/${d?.year} г.";
  return date;
}
