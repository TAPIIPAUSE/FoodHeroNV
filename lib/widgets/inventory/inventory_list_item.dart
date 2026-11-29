import 'package:flutter/material.dart';
import 'package:foodhero/fonts.dart';
import 'package:foodhero/pages/foodDetails.dart';
import 'package:foodhero/theme.dart';

class InventoryListItem extends StatelessWidget {
  final int foodid;
  final String foodname;
  final String img;
  final String consuming;
  final String remaining;
  final DateTime expired;
  final double progressbar;

  const InventoryListItem({
    super.key,
    required this.foodid,
    required this.foodname,
    required this.img,
    required this.expired,
    required this.progressbar,
    required this.consuming,
    required this.remaining,
  });

  String? get _localAsset {
    final name = foodname.toLowerCase();
    if (name.contains('banana')) return 'assets/images/banana.jpg';
    if (name.contains('apple')) return 'assets/images/apples.jpg';
    if (name.contains('tomato')) return 'assets/images/tomatoes.jpg';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final hasConsuming =
        consuming.trim().isNotEmpty && !consuming.trim().startsWith('0');
    final daysLeft = expired.difference(DateTime.now()).inDays;
    final expiryLabel = daysLeft < 0
        ? 'Expired'
        : daysLeft == 0
            ? 'Expires today'
            : '$daysLeft days left';

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => foodDetails(FoodID: foodid),
          ),
        );
      },
      child: LayoutBuilder(
        builder: (context, constraints) {
          final cardHeight = constraints.maxWidth < 320 ? 84.0 : 90.0;
          final imageWidth =
              (constraints.maxWidth * 0.27).clamp(64.0, 94.0).toDouble();
          final nameSize =
              (constraints.maxWidth * 0.075).clamp(20.0, 27.0).toDouble();
          final percent = (progressbar / 100).clamp(0.0, 1.0);

          return Container(
            height: cardHeight,
            width: double.infinity,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppTheme.softBlue,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Container(
                  width: imageWidth,
                  height: double.infinity,
                  decoration: BoxDecoration(
                    color: AppTheme.mainBlue,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _buildImage(),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              foodname,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FontsTheme.mouseMemoirs_30Black().copyWith(
                                fontSize: nameSize,
                                height: 1,
                                letterSpacing: 1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Container(
                            constraints: const BoxConstraints(
                              minWidth: 48,
                              maxWidth: 92,
                            ),
                            height: 22,
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            decoration: BoxDecoration(
                              color: AppTheme.greenMainTheme,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              remaining,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: FontsTheme.hindBold_15().copyWith(
                                fontSize: 10,
                                height: 1,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        hasConsuming ? 'Consuming $consuming' : expiryLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FontsTheme.hind_15().copyWith(
                          fontSize: 10,
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 3),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: SizedBox(
                          height: 8,
                          width: double.infinity,
                          child: Stack(
                            children: [
                              const ColoredBox(color: Colors.white),
                              FractionallySizedBox(
                                widthFactor: percent,
                                child: const ColoredBox(
                                  color: AppTheme.softOrange,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildImage() {
    final asset = _localAsset;
    if (asset != null) {
      return Image.asset(
        asset,
        fit: BoxFit.cover,
        width: 94,
        height: 62,
      );
    }
    if (img.isNotEmpty && !img.startsWith('assets/')) {
      return Image.network(
        img,
        fit: BoxFit.cover,
        width: 94,
        height: 62,
        errorBuilder: (_, __, ___) => _fallbackImage(),
      );
    }
    return _fallbackImage();
  }

  Widget _fallbackImage() {
    return Image.asset(
      'assets/images/Image_not_available.png',
      fit: BoxFit.cover,
    );
  }
}
