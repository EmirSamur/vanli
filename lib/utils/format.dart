/// Fiyat ve ay biçimlendirme. intl paketi kullanılmadığı için elle yazıldı.

/// 1250 → "1.250 ₺", 1250.5 → "1.250,50 ₺"
String formatPrice(double value) {
  final whole = value.truncate();
  final cents = ((value - whole) * 100).round();
  final digits = whole.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write('.');
    buffer.write(digits[i]);
  }
  final sign = value < 0 ? '-' : '';
  final decimals = cents == 0 ? '' : ',${cents.toString().padLeft(2, '0')}';
  return '$sign$buffer$decimals ₺';
}

const monthNames = [
  'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
  'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık',
];

const monthShort = ['O', 'Ş', 'M', 'N', 'M', 'H', 'T', 'A', 'E', 'E', 'K', 'A'];

/// [7,8,9,10] → "Temmuz – Ekim", [10,11,12,1,2] → "Ekim – Şubat", hepsi → "Her mevsim"
String seasonLabel(List<int> months) {
  final set = months.toSet();
  if (set.length >= 12) return 'Her mevsim';
  if (set.isEmpty) return '-';
  // Sezonun başlangıcı: kendinden önceki ay sezonda olmayan ay
  final start = set.firstWhere((m) => !set.contains(m == 1 ? 12 : m - 1), orElse: () => set.first);
  var end = start;
  while (set.contains(end == 12 ? 1 : end + 1) && (end == 12 ? 1 : end + 1) != start) {
    end = end == 12 ? 1 : end + 1;
  }
  if (start == end) return monthNames[start - 1];
  return '${monthNames[start - 1]} – ${monthNames[end - 1]}';
}
