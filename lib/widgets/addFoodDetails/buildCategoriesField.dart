import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:foodhero/fonts.dart';
import 'package:foodhero/theme.dart';

String selectedCategory = '';

class BuildCategoriesField extends StatefulWidget {
  final String label;
  final IconData icon;
  final List<String> items;
  final String initialValue;
  final ValueChanged<String?> onChanged; // Callback to notify the parent

  const BuildCategoriesField(
      {super.key,
      required this.label,
      required this.icon,
      required this.items,
      required this.initialValue,
      required this.onChanged});
  @override
  State<BuildCategoriesField> createState() => _CategoriesField();
}

class _CategoriesField extends State<BuildCategoriesField> {
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();
    // Set the initial selected value from the parent
    _selectedCategory = widget.initialValue;
  }

  @override
  void didUpdateWidget(BuildCategoriesField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      setState(() {
        _selectedCategory = widget.initialValue;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              padding: EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                color: AppTheme.pastelSoftBlue,
              ),
              height: 60,
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Container(
                          width: 120,
                          child: Text(
                            widget.label,
                            style: FontsTheme.mouseMemoirs_30Black(),
                          ),
                        )
                      ],
                    ),
                  ),
                  SizedBox(
                      width: 215,
                      child: Container(
                        padding: EdgeInsets.symmetric(horizontal: 10.0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(5.0),
                          border: Border.all(
                              color: AppTheme.greenMainTheme,
                              width: 2.0), // Set border color and width
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selectedCategory,
                            isExpanded: true,
                            icon: Icon(widget.icon),
                            dropdownColor: AppTheme.pastelSoftBlue,
                            items: widget.items.map((String item) {
                              return DropdownMenuItem<String>(
                                value: item,
                                child: Text(
                                  item,
                                  style: FontsTheme.mouseMemoirs_30Black(),
                                ),
                              );
                            }).toList(),
                            onChanged: (String? newValue) {
                              if (newValue != null) {
                                setState(() {
                                  selectedCategory = newValue;
                                });
                                widget.onChanged(newValue);
                              }
                            },
                          ),
                        ),
                      )),
                ],
              ))
        ],
      ),
    );
  }
}
