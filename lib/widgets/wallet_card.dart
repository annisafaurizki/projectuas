import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class WalletCard extends StatelessWidget {
  final String name;
  final double income;
  final double expense;
  final double balance;

  const WalletCard({
    super.key,
    required this.name,
    required this.income,
    required this.expense,
    required this.balance,
  });

  String _format(double val) {
    return NumberFormat.currency(
          locale: 'id_ID',
          symbol: 'Rp ',
          decimalDigits: 0,
        ).format(val) +
        '.-';
  }

  @override
  Widget build(BuildContext context) {
    final isNegative = balance < 0;
    final bgColor = isNegative ? Colors.red : Colors.green;
    final textColor = Colors.white;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            name,
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
              fontFamily: 'ComicNeue',
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _format(balance),
            style: TextStyle(
              color: textColor,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontFamily: 'ComicNeue',
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Icon(Icons.arrow_upward, color: textColor, size: 16),
                  Text('Pemasukan',
                      style:
                          TextStyle(color: textColor, fontFamily: 'ComicNeue')),
                  Text(_format(income),
                      style:
                          TextStyle(color: textColor, fontFamily: 'ComicNeue')),
                ],
              ),
              Column(
                children: [
                  Icon(Icons.arrow_downward, color: textColor, size: 16),
                  Text('Pengeluaran',
                      style:
                          TextStyle(color: textColor, fontFamily: 'ComicNeue')),
                  Text(_format(expense),
                      style:
                          TextStyle(color: textColor, fontFamily: 'ComicNeue')),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }
}
