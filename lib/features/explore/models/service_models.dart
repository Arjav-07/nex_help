import 'package:flutter/material.dart';

/// Category model for service exploration
class CategoryModel {
  final String id;
  final String name;
  final String shortName;
  final IconData icon;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.icon,
  });
}

/// Service model for on-demand services
class ServiceItemModel {
  final String id;
  final String title;
  final String subtitle;
  final String categoryId;
  final String categoryName;
  final double rating;
  final String reviews;
  final int originalPrice;
  final int price;
  final String imageUrl;
  final bool isCertified;
  final String arrivalTime;

  const ServiceItemModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.categoryId,
    required this.categoryName,
    required this.rating,
    required this.reviews,
    required this.originalPrice,
    required this.price,
    required this.imageUrl,
    this.isCertified = true,
    this.arrivalTime = '30m Arrival',
  });
}
