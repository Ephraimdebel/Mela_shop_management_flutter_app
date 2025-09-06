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
        border: Border(left: BorderSide(color: borderColor, width: 4)),
        color: const Color(0xFF1A237E),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 12, color: Colors.grey),
              const SizedBox(width: 2),
              Text(
                category,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              const Spacer(),
              // stock/sold badge
              Container(
                // padding: const EdgeInsets.symmetric(horizontal: 1, vertical: 2),
                decoration: BoxDecoration(
                  color: borderColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$count ${onClick != null ? "in stock" : "sold"}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.grey,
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
                  icon: const Icon(Icons.more_vert),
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
                            color: Colors.grey[400],
                          ),
                        ),
                      // const SizedBox(width: 4),
                      Text(
                        '$buyPrice Birr',
                        style: TextStyle(fontSize: 12, color: Colors.grey[400]),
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
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
            ],
          ),
          if (onClick != null)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onClick,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  backgroundColor: const Color(0xFF0D1344),
                ),
                child: const Text('Sell Product'),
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
