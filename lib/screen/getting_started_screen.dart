import 'package:flutter/material.dart';
import 'package:workout/auth/auth.dart';
import 'package:workout/widgets/curved_arc.dart';
import 'package:workout/widgets/slide_to_start_button.dart';

class GettingStartedScreen extends StatelessWidget {
  const GettingStartedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Stack(
                children: [
                  Column(
                    children: [
                      CustomPaint(
                        size: Size(double.infinity, 230),
                        painter: CurvedArc(),
                      ),
                      CustomPaint(
                        size: Size(double.infinity, 230),
                        painter: CurvedArc(),
                      )
                    ],
                  ),
                  Image.asset(
                    'assets/images/man.png',
                    width: double.infinity,
                    fit: BoxFit.cover,
                  )
                ],
              ),
              Column(
                children: [
                  Text(
                    'Stay on Top of Your Health',
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold
                    ), textAlign: TextAlign.center,
                  ),
                  SlideToStartButton(
                    onSlideComplete: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Auth()),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}