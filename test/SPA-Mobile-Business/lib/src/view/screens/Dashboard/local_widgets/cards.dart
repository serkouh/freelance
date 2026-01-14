import 'package:flutter/material.dart';
import 'package:spabuisiness/translation/drawer_tr.dart';

class AnimatedCard extends StatefulWidget {
  final String imagePath;
  final String value;
  final String label;

  AnimatedCard({
    required this.imagePath,
    required this.value,
    required this.label,
  });

  @override
  _AnimatedCardState createState() => _AnimatedCardState();
}

class _AnimatedCardState extends State<AnimatedCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1000),
    );
    _animation =
        Tween<double>(begin: 0.4, end: 1.0).animate(_animationController);
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Transform.scale(
          scale: _animation.value,
          child: AnimatedOpacity(
            opacity: _animation.value,
            duration: const Duration(milliseconds: 350),
            child: Container(
              // width: MediaQuery.of(context).size.width / 5,
              // width: 100,
              // decoration: BoxDecoration(
              //   borderRadius: BorderRadius.circular(10), // Set the border radius here
              //   boxShadow: [
              //     BoxShadow(
              //       color: Colors.grey.withOpacity(0.5),
              //       spreadRadius: 1,
              //       blurRadius: 5,
              //       offset: const Offset(0, 3),
              //     ),
              //   ],
              // ),
              child: Card(
                elevation: 2,
                // elevation: 0,
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                      10), // Same border radius for the card shape
                  side: BorderSide(
                    color: MainColor.withOpacity(0.3),
                    width: 0.8,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Image.asset(
                        widget.imagePath,
                        width: 40,
                        height: 40,
                      ),
                    ),
                    SizedBox(width: 30),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.0),
                      child: Text(
                        widget.value.padLeft(2, '0'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: MainColor,
                        ),
                      ),
                    ),
                    Container(
                      child: Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            widget.label,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              height: 1.0,
                              color: MainColor,
                              fontSize: 11.0,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
