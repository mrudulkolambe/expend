String formatCurrency(double amount, {bool showDecimals = false}) {
  final isNegative = amount < 0;
  final absoluteAmount = amount.abs();
  
  final str = absoluteAmount.toStringAsFixed(showDecimals ? 2 : 0);
  final parts = str.split('.');
  final integerPart = parts[0];
  final decimalPart = parts.length > 1 ? '.${parts[1]}' : '';
  
  String formattedInteger;
  if (integerPart.length <= 3) {
    formattedInteger = integerPart;
  } else {
    final lastThree = integerPart.substring(integerPart.length - 3);
    final otherParts = integerPart.substring(0, integerPart.length - 3);
    
    String temp = "";
    int count = 0;
    for (int i = otherParts.length - 1; i >= 0; i--) {
      temp = otherParts[i] + temp;
      count++;
      if (count == 2 && i != 0) {
        temp = ',$temp';
        count = 0;
      }
    }
    formattedInteger = '$temp,$lastThree';
  }
  
  final sign = isNegative ? '-' : '';
  return '${sign}₹$formattedInteger$decimalPart';
}
