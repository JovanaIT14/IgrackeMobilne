String formatOrderDate(DateTime date, {bool includeTime = false}) {
  final local = date.toLocal();
  final day = local.day.toString().padLeft(2, '0');
  final month = local.month.toString().padLeft(2, '0');
  final formattedDate = '$day.$month.${local.year}.';
  if (!includeTime) return formattedDate;

  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '$formattedDate $hour:$minute';
}
