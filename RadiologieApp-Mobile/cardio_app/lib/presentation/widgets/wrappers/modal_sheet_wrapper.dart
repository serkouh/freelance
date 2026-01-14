import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/config/theme/spacing.dart';
import 'package:radiologieapp/presentation/widgets/default_title.dart';
import 'package:radiologieapp/presentation/widgets/ui/icon_button_ui.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class ModalSheetWrapper extends StatefulWidget {
  final Widget child;
  final double? height;
  final String? title;
  final Function()? back;
  const ModalSheetWrapper(
      {Key? key, required this.child, this.height, this.title, this.back})
      : super(key: key);

  @override
  _ModalSheetWrapperState createState() => _ModalSheetWrapperState();
}

class _ModalSheetWrapperState extends State<ModalSheetWrapper> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Wrap(
        children: [
          Container(
            height: widget.height ?? widget.height,
            padding: EdgeInsets.symmetric(
              vertical: Paddings.large,
            ),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            width: double.infinity,
            child: widget.height == null
                ? Wrap(
                    children: [
                      if (widget.title != null)
                        SheetHeader(title: widget.title!),
                      widget.child,
                    ],
                  )
                : Column(
                    children: [
                      if (widget.title != null)
                        SheetHeader(
                          title: widget.title!,
                          back: widget.back,
                        ),
                      Expanded(
                        child: widget.child,
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class SheetHeader extends StatelessWidget {
  const SheetHeader({
    super.key,
    required this.title,
    this.back,
  });
  final Function()? back;

  final String title;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Paddings.base,
          ),
          child: Row(
            children: [
              if (back != null)
                IconButtonUI(
                  icon: Remix.arrow_go_back_line,
                  onPressed: () {
                    back!();
                  },
                ),
              SizedBox(
                width: 20,
              ),
              Expanded(
                child: DefaultTitle(
                  title: title,
                  padding: EdgeInsets.zero,
                ),
              ),
              IconButtonUI(
                icon: Remix.close_line,
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          ),
        ),
        Divider(
          color: AppColors.primaryGray,
          height: Spacing.extra,
        ),
      ],
    );
  }
}
