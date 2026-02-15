import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class PageNotFoundPage extends StatelessWidget {
  const PageNotFoundPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Text(
          '404 - Página no encontrada',
          style: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
