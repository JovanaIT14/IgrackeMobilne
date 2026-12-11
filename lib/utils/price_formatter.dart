String formatPrice(double price) {
  final parts = price.toStringAsFixed(2).split('.');
  final amount = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return parts.last == '00' ? '$amount RSD' : '$amount,${parts.last} RSD';
}
