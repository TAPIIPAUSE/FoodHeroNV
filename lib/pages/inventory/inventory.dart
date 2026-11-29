import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:foodhero/fonts.dart';
import 'package:foodhero/models/inventoryfood_model.dart';
import 'package:foodhero/pages/addFoodDetails.dart';
import 'package:foodhero/pages/api/ApiUserFood.dart';
import 'package:foodhero/theme.dart';
import 'package:foodhero/widgets/inventory/inventory_list_item.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Inventory extends StatefulWidget {
  final String initialFoodCategory;

  const Inventory({super.key, this.initialFoodCategory = 'All food'});

  @override
  State<Inventory> createState() => _InventoryState();
}

class _InventoryState extends State<Inventory> {
  late String foodCategory;
  late final Future<InventoryFoodData?> _inventoryFuture;
  final ScrollController _foodScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    foodCategory = widget.initialFoodCategory;
    _inventoryFuture = _loadInventoryFood();
  }

  Future<InventoryFoodData?> _loadInventoryFood() async {
    final prefs = await SharedPreferences.getInstance();
    final hID = prefs.getInt('hID');
    if (hID == null) return null;
    return APIFood().getInventoryFood(hID);
  }

  Future<bool?> _showBackDialog() {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Exit'),
        content: const Text('Do you want to exit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('No'),
          ),
          TextButton(
            onPressed: () => context.go('/login'),
            child: const Text('Yes'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _foodScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final shouldPop = await _showBackDialog();
          if (shouldPop == true && context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: AppTheme.greenMainTheme,
        body: SafeArea(
          top: true,
          bottom: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final height = constraints.maxHeight;
              final compact = width < 360 || height < 600;
              final headerHeight = (height * 0.12).clamp(52.0, 76.0);
              final suggestionHeight = compact
                  ? (height * 0.31).clamp(112.0, 145.0)
                  : (height * 0.27).clamp(160.0, 184.0);
              final panelHeight = height - headerHeight - suggestionHeight;
              final optionBarHeight = math
                  .min(247.0, math.max(0.0, panelHeight - (compact ? 128 : 150)));
              final navWidth = math.min(width - 16, 390.0);

              return Stack(
                children: [
                  Column(
                    children: [
                      SizedBox(
                        height: headerHeight,
                        child: const _Header(),
                      ),
                      SizedBox(height: compact ? 2 : 4),
                      SizedBox(
                        height: suggestionHeight,
                        width: double.infinity,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: _SuggestionCard(compact: compact),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                            color: AppTheme.mainBlue,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(30),
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                top: compact ? 6 : 12,
                                left: 14,
                                right: 14,
                                height: compact ? 42 : 50,
                                child: _InventorySelector(
                                  foodCategory: foodCategory,
                                ),
                              ),
                              Positioned(
                                top: compact ? 52 : 68,
                                left: 8,
                                right: 8,
                                bottom: 70,
                                child: FutureBuilder<InventoryFoodData?>(
                                  future: _inventoryFuture,
                                  builder: (context, snapshot) {
                                    if (snapshot.connectionState ==
                                        ConnectionState.waiting) {
                                      return const Center(
                                        child: CircularProgressIndicator(
                                          color: AppTheme.softGreen,
                                        ),
                                      );
                                    }
                                    if (snapshot.hasError) {
                                      return Center(
                                        child: Text(
                                          'Unable to load inventory',
                                          style: FontsTheme.hind_15().copyWith(
                                            color: Colors.white,
                                          ),
                                        ),
                                      );
                                    }

                                    final data = snapshot.data;
                                    final foods = data?.foodItems
                                            .where(
                                              (food) => !food.remaining
                                                  .trim()
                                                  .startsWith('0'),
                                            )
                                            .toList() ??
                                        <Food>[];

                                    if (foods.isEmpty) {
                                      return Center(
                                        child: Text(
                                          'No food items found',
                                          style: FontsTheme.hind_15().copyWith(
                                            color: Colors.white,
                                          ),
                                        ),
                                      );
                                    }

                                    return ListView.separated(
                                      controller: _foodScrollController,
                                      padding: const EdgeInsets.only(bottom: 8),
                                      itemCount: foods.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(height: 8),
                                      itemBuilder: (context, index) {
                                        final food = foods[index];
                                        return InventoryListItem(
                                          foodid: food.foodId,
                                          foodname: food.foodName,
                                          img: food.url,
                                          expired: food.expired,
                                          progressbar: 74,
                                          consuming: food.consuming,
                                          remaining: food.remaining,
                                        );
                                      },
                                    );
                                  },
                                ),
                              ),
                              Positioned(
                                right: 6,
                                bottom: 70,
                                width: 52,
                                height: optionBarHeight,
                                child: const _OptionBar(),
                              ),
                              Positioned(
                                left: (width - navWidth) / 2,
                                bottom: 5,
                                width: navWidth,
                                height: compact ? 56 : 60,
                                child: const _BottomNav(),
                              ),
                              Positioned(
                                bottom: compact ? 34 : 40,
                                left: (width - 56) / 2,
                                child: SizedBox(
                                  width: 56,
                                  height: 56,
                                  child: FloatingActionButton(
                                    onPressed: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => addFoodDetails(),
                                        ),
                                      );
                                    },
                                    shape: const CircleBorder(),
                                    backgroundColor: AppTheme.greenMainTheme,
                                    foregroundColor: Colors.white,
                                    elevation: 4,
                                    child: const Icon(Icons.add, size: 28),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final titleSize = (width * 0.13).clamp(34.0, 50.0);
    final iconSize = (width * 0.075).clamp(22.0, 30.0);
    return Container(
      color: AppTheme.greenMainTheme,
      padding: EdgeInsets.symmetric(horizontal: width < 340 ? 0 : 6),
      child: Row(
        children: [
          IconButton(
            onPressed: () {},
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
            icon: Icon(
              Icons.person,
              color: Colors.white,
              size: iconSize,
            ),
          ),
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'Inventory',
                  style: FontsTheme.mouseMemoirs_50Black().copyWith(
                    color: Colors.white,
                    fontSize: titleSize,
                    letterSpacing: 1,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: () => context.push('/notification'),
            visualDensity: VisualDensity.compact,
            constraints: const BoxConstraints.tightFor(width: 40, height: 40),
            padding: EdgeInsets.zero,
            icon: Image.asset(
              'assets/images/Alarm.png',
              width: iconSize,
              height: iconSize,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.notifications,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  final bool compact;

  const _SuggestionCard({required this.compact});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.mainBlue,
        border: Border.all(color: AppTheme.greenMainTheme, width: 5),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: EdgeInsets.fromLTRB(
        compact ? 9 : 14,
        compact ? 6 : 8,
        compact ? 8 : 12,
        compact ? 6 : 8,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final ringSize = compact ? 58.0 : 75.0;
          final textSize = compact ? 12.0 : 15.0;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth - ringSize - 8,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      height: compact ? 24 : 28,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppTheme.softGreen,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Today 29 March 2024',
                          style: FontsTheme.mouseMemoirs_30Black().copyWith(
                            fontSize: compact ? 24 : 30,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: compact ? 2 : 6),
                    Text(
                      'Things you should eat today:',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FontsTheme.hindBold_15().copyWith(
                        color: Colors.white,
                        fontSize: textSize,
                        height: 1.2,
                      ),
                    ),
                    Text(
                      'Tomatoes expire tomorrow',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: FontsTheme.hind_15().copyWith(
                        color: Colors.white,
                        fontSize: textSize,
                        height: 1.2,
                      ),
                    ),
                    if (!compact) ...[
                      Text(
                        'Lettuce expires in 2 days',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FontsTheme.hind_15().copyWith(
                          color: Colors.white,
                          fontSize: textSize,
                          height: 1.2,
                        ),
                      ),
                      Text(
                        'Yogurt should be eaten before the next 3 days',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: FontsTheme.hind_15().copyWith(
                          color: Colors.white,
                          fontSize: textSize,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 3),
                    ],
                    RichText(
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      text: TextSpan(
                        style: FontsTheme.hindBold_15().copyWith(
                          color: Colors.white,
                          fontSize: textSize,
                          height: 1.2,
                        ),
                        children: const [
                          TextSpan(text: 'Another '),
                          TextSpan(
                            text: '68%',
                            style: TextStyle(color: AppTheme.softOrange),
                          ),
                          TextSpan(text: ' of All food will '),
                          TextSpan(
                            text: 'be wasted',
                            style:
                                TextStyle(color: AppTheme.softRedCancleWasted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 4, top: compact ? 28 : 37),
                child: SizedBox(
                  width: ringSize,
                  height: ringSize,
                  child: const _ProgressRing(),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProgressRing extends StatelessWidget {
  const _ProgressRing();

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ProgressRingPainter(),
      child: const Center(
        child: Text(
          '68%',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final background = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawCircle(center, radius, background);

    final paint = Paint()
      ..shader = const SweepGradient(
        startAngle: -math.pi / 2,
        colors: [
          AppTheme.softGreen,
          AppTheme.softOrange,
          AppTheme.softRedCancleWasted,
        ],
      ).createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 8;
    canvas.drawArc(
      rect,
      -math.pi / 2,
      math.pi * 2 * 0.68,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _InventorySelector extends StatelessWidget {
  final String foodCategory;

  const _InventorySelector({required this.foodCategory});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final fontSize = (constraints.maxWidth * 0.085).clamp(20.0, 30.0);
        final categoryWidth = (constraints.maxWidth * 0.34).clamp(84.0, 132.0);
        return Row(
          children: [
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  'Refrigerator',
                  style: FontsTheme.mouseMemoirs_30White().copyWith(
                    fontSize: fontSize,
                    height: 1,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.swap_horiz,
              color: Colors.white,
              size: (fontSize * 0.8).clamp(18.0, 24.0),
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: () => context.push('/category'),
              child: Container(
                height: 38,
                width: categoryWidth,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF8DD7D3),
                  borderRadius: BorderRadius.circular(40),
                ),
                child: Text(
                  foodCategory,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FontsTheme.mouseMemoirs_20().copyWith(
                    fontSize: (fontSize * 0.67).clamp(14.0, 20.0),
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _OptionBar extends StatelessWidget {
  const _OptionBar();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final iconSize = (constraints.maxHeight / 5 * 0.55).clamp(10.0, 21.0);

        Widget action(IconData icon, VoidCallback onTap) {
          return Expanded(
            child: IconButton(
              onPressed: onTap,
              icon: Icon(icon, color: const Color(0xFF3667BB), size: iconSize),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.expand(),
              visualDensity: VisualDensity.compact,
            ),
          );
        }

        return Container(
          decoration: BoxDecoration(
            color: const Color(0xFF8DD7D3),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.25),
              width: 5,
            ),
          ),
          child: Column(
            children: [
              action(Icons.history, () {}),
              action(Icons.more_horiz, () {}),
              action(Icons.grid_view, () {}),
              action(Icons.swap_horiz, () {}),
              action(Icons.search, () => context.push('/searchitem')),
            ],
          ),
        );
      },
    );
  }
}

class _BottomNav extends StatelessWidget {
  const _BottomNav();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.greenMainTheme,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.5),
          width: 5,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _navItem(context, Icons.inventory_2, 'Inventory', true,
              '/inventory/All food'),
          _navItem(context, Icons.restaurant, 'Consume', false, '/consumed'),
          _navItem(context, Icons.grid_view, 'Dashboard', false, '/inter_org'),
          _navItem(context, Icons.people, 'Household &\norganization', false,
              '/HouseOrga'),
        ],
      ),
    );
  }

  Widget _navItem(
    BuildContext context,
    IconData icon,
    String label,
    bool active,
    String route,
  ) {
    final width = MediaQuery.sizeOf(context).width;
    final iconSize = (width * 0.05).clamp(16.0, 20.0);
    final labelSize = (width * 0.024).clamp(8.0, 9.5);
    return Expanded(
      child: InkWell(
        onTap: () => context.go(route),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: iconSize,
              color: active ? AppTheme.lightGreenBackground : Colors.white,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              style: FontsTheme.hind_15().copyWith(
                color: active ? AppTheme.lightGreenBackground : Colors.white,
                fontSize: labelSize,
                height: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
