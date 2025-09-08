import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:hiracosmetics/core/enums/card_menu_action.dart';

class ProductCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String category;
  final num buyPrice;
  final num? price;
  final Color borderColor;
  final int count;
  final String date;
  final VoidCallback? onClick; // Sell button callback
  final VoidCallback? onTap;
  final VoidCallback? onDelete; // Card tap callback (e.g. edit)

  const ProductCard({
    super.key,
    required this.icon,
    required this.category,
    required this.label,
    required this.count,
    required this.borderColor,
    required this.buyPrice,
    required this.date,
    this.price,
    this.onClick,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cardContent = Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        // i want full border
        border: Border.all(color: borderColor, width: 1),
        // color: const Color(0xFF1A237E),
        // card theme
        color: Theme.of(context).cardTheme.color,

        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 12,
                color: Theme.of(context).textTheme.bodyMedium?.color,
              ),
              const SizedBox(width: 2),
              Text(
                category,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
              ),
              const Spacer(),
              // stock/sold badge
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: borderColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count ${onClick != null ? "in stock" : "sold"}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color.fromARGB(255, 143, 141, 141),
                    fontSize: 12,
                  ),
                ),
              ),
              // delete button (optional)
              if (onDelete != null) ...[
                // const SizedBox(width: 2),
                // IconButton(
                //   onPressed: onDelete,
                //   icon: const Icon(
                //     Icons.delete,
                //     color: Colors.redAccent,
                //     size: 18,
                //   ),
                //   tooltip: "Delete",
                // ),
                PopupMenuButton<CardMenuAction>(
                  icon: Icon(
                    Icons.more_vert,
                    color: Theme.of(context).iconTheme.color,
                  ),
                  onSelected: (value) async {
                    switch (value) {
                      case CardMenuAction.edit:
                        onTap?.call();
                        break;
                      case CardMenuAction.delete:
                        onDelete?.call();
                        break;
                    }
                  },
                  itemBuilder:
                      (context) => [
                        PopupMenuItem(
                          child: const Text("Edit"),
                          value: CardMenuAction.edit,
                        ),
                        PopupMenuItem(
                          child: const Text("Delete"),
                          value: CardMenuAction.delete,
                        ),
                      ],
                ),
              ],
            ],
          ),

          // const SizedBox(height: 4),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              Row(
                children: [
                  Column(
                    children: [
                      if (price != null)
                        Text(
                          '$price Birr',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                          ),
                        ),
                      // const SizedBox(width: 4),
                      Text(
                        '$buyPrice Birr',
                        style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                  // change the date format to a more readable one
                  const Spacer(),
                  Text(
                    date.isNotEmpty
                        ? DateTime.tryParse(
                              date,
                            )?.toLocal().toString().split(' ').first ??
                            date
                        : 'No date',
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ],
          ),
          if (onClick != null)
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: onClick,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(
                      color: borderColor, // border color
                      width: 1.5, // border width
                    ),
                  ),
                  backgroundColor: Theme.of(context).colorScheme.onSecondary,
                ),
                child: Text(
                  'Sell Product',
                  style: TextStyle(
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
              ),
            ),
        ],
      ),
    );

    // ✅ Wrap with InkWell only if onTap is provided
    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: cardContent,
      );
    }

    return cardContent;
  }
}
