import 'package:flutter/material.dart';

import '../data/company.dart';

/// Rounded square with the company's initials. Replace with the real logo image later.
class CompanyLogo extends StatelessWidget {
  const CompanyLogo({super.key, required this.company, this.size = 52});

  final Company company;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Color(company.color),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Text(
        company.initials,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: size * 0.34,
        ),
      ),
    );
  }
}
