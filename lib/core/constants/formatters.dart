String formatRupiah(int amount, {bool signed = false, bool isCredit = true}) {
  final absAmount = amount.abs();
  final digits = absAmount.toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final posFromRight = digits.length - i;
    if (i > 0 && posFromRight % 3 == 0) {
      buffer.write('.');
    }
    buffer.write(digits[i]);
  }
  final formatted = 'Rp ${buffer.toString()}';
  if (!signed || absAmount == 0) return formatted;
  return isCredit ? '+$formatted' : '-$formatted';
}

const _monthAbbreviations = [
  'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
  'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
];

/// Label tanggal singkat berbahasa Indonesia, mis. `27 Des 2026`.
String formatDateLabel(DateTime date) {
  return '${date.day} ${_monthAbbreviations[date.month - 1]} ${date.year}';
}
