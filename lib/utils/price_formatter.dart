String formatPrice(double price) {
  if (!price.isFinite || price < 0 || price >= 1e21) return '—';

  final parts = price.toStringAsFixed(2).split('.');
  final amount = parts.first.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return parts.last == '00' ? '$amount RSD' : '$amount,${parts.last} RSD';
}
