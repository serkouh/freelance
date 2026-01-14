import 'package:flutter/material.dart';

import 'package:shimmer/shimmer.dart';

import '../utils/colors.dart';
import 'spaces.dart';

class ShimmerWidget extends StatelessWidget {
  const ShimmerWidget({key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: const Color.fromARGB(255, 224, 224, 224),
      highlightColor: const Color.fromARGB(255, 245, 245, 245),
      enabled: true,
      child: ListView.builder(
        padding: EdgeInsets.zero,
        itemBuilder: (_, index) => Padding(
          padding: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                color: const Color.fromARGB(255, 255, 255, 255),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    spreadRadius: 1,
                    blurRadius: 3,
                    offset: const Offset(0, 2), // changes position of shadow
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 22,
                    child: Padding(
                      padding: const EdgeInsets.all(
                        10.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SizedBox(
                                child: Text(
                                  "gfqdsgdqsfg",
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                      fontFamily: "Poppins",
                                      letterSpacing: 1.0,
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: MyColors.darkBlue),
                                ),
                              ),
                            ],
                          ),
                          Text(
                            "sqdqsd",
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontFamily: "Poppins",
                                fontWeight: FontWeight.w600,
                                color: MyColors.lightBlue),
                          ),
                          kSpaceVert15,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.work_outline,
                                      color: MyColors.darkGray,
                                    ),
                                    kSpaceHor10,
                                    Text(
                                      'remote',
                                      style: TextStyle(
                                          fontFamily: "Poppins",
                                          fontWeight: FontWeight.w400,
                                          fontSize: 12,
                                          color: MyColors.darkGray),
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.location_on_outlined,
                                      color: MyColors.darkGray,
                                    ),
                                    kSpaceHor10,
                                    SizedBox(
                                      child: SizedBox(
                                          child: Text(
                                        "N/A",
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontFamily: "Poppins",
                                            fontWeight: FontWeight.w400,
                                            fontSize: 12,
                                            color: MyColors.darkGray),
                                      )),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          kSpaceVert10,
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              SizedBox(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.alarm_outlined,
                                      color: MyColors.darkGray,
                                    ),
                                    kSpaceHor10,
                                    /*Text(
                                widget.advertisement.datetime.toString(),
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontFamily: "Poppins",
                                    fontWeight: FontWeight.w400,
                                    fontSize: 12,
                                    color: MyColors.darkGray),
                              ),*/
                                  ],
                                ),
                              ),
                              SizedBox(
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.euro,
                                      color: MyColors.darkGray,
                                    ),
                                    kSpaceHor10,
                                    SizedBox(
                                      child: Text(
                                        "N/A",
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                            fontFamily: "Poppins",
                                            fontWeight: FontWeight.w400,
                                            fontSize: 12,
                                            color: MyColors.darkGray),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        itemCount: 6,
      ),
    );
  }
}
