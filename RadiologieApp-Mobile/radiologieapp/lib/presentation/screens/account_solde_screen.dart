import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:radiologieapp/config/theme/font_sizes.dart';
import 'package:radiologieapp/config/theme/paddings.dart';
import 'package:radiologieapp/presentation/widgets/custom_chip.dart';
import 'package:radiologieapp/presentation/widgets/section_title.dart';
import 'package:flutter/material.dart';
import 'package:remixicon/remixicon.dart';

class AccountSoldeScreen extends StatefulWidget {
  const AccountSoldeScreen({super.key});

  @override
  State<AccountSoldeScreen> createState() => _AccountSoldeScreenState();
}

class _AccountSoldeScreenState extends State<AccountSoldeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _appBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitle(
              title: 'Portefeuille',
              titleSize: FontSizes.xl3,
            ),

            /// rush wallet
            _rushWalletCard(),

            /// payment methods
            _paymentMethods(),
          ],
        ),
      ),
    );
  }

  Widget _paymentMethods() {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Payment Methods',
          ),
          const SizedBox(height: 20),
          _paymentOption(
            icon: 'assets/images/icons/mastercard-icon.png',
            title: '**** 1234',
            onTap: () {},
          ),
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Paddings.base,
            ),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                IntrinsicWidth(
                  child: CustomChip(
                    onPressed: () {},
                    text: 'Add payment method',
                    dropdownIcon: false,
                    icon: Remix.add_line,
                  ),
                ),
                const SizedBox(width: 10),
                IntrinsicWidth(
                  child: CustomChip(
                    onPressed: () {},
                    text: 'Ajouter solde',
                    dropdownIcon: false,
                    icon: Remix.add_line,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentOption({
    required String icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return MaterialButton(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      padding: EdgeInsets.symmetric(
        vertical: 10,
        horizontal: Paddings.base,
      ),
      onPressed: onTap,
      child: Row(
        children: [
          Image(
            image: AssetImage(icon),
            width: 30,
            height: 30,
          ),
          const SizedBox(width: 16),
          Text(
            title,
            style: TextStyle(
              fontSize: FontSizes.base,
              color: Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _rushWalletCard() {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () {
        // TODO: we can show transactions screen
      },
      child: Container(
        margin: EdgeInsets.all(Paddings.base),
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 24,
        ),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              AppColors.primaryWhite,
              AppColors.primaryGray,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.primaryBlack.withOpacity(0.05),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryBlack.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: const Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'SWAP Rx Cash',
                    style: TextStyle(
                      fontSize: FontSizes.sm,
                      color: AppColors.primaryBlack,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    '€ 154.42',
                    style: TextStyle(
                      fontSize: FontSizes.xl3,
                      color: AppColors.primaryBlack,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Remix.arrow_right_s_line,
              size: FontSizes.xl2,
              color: AppColors.primaryBlack,
            ),
          ],
        ),
      ),
    );
  }

  AppBar _appBar() {
    return AppBar(
      leading: IconButton(
        icon: const Icon(
          Remix.arrow_left_line,
          size: FontSizes.xl4,
        ),
        onPressed: () {
          Navigator.of(context).pop();
        },
      ),
    );
  }
}
