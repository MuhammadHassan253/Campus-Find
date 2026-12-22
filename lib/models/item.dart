import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

enum ItemType { lost, found }
const itemCategories = ['Electronics', 'Books', 'Bags', 'Accessories', 'Other'];

class Item {
  final String id, title, category, location, date, description, postedBy,
      status, ownerId, contact, photoUrl, photoPath;
  final Uint8List? photoBytes, thumbnailBytes;
  final bool hasFullPhoto;
  final ItemType type;
  final DateTime createdAt;
  const Item({
    required this.id, required this.title, required this.type,
    required this.category, required this.location, required this.date,
    required this.description, required this.postedBy, required this.status,
    required this.ownerId, required this.contact, required this.photoUrl,
    required this.photoPath, required this.createdAt, this.photoBytes, this.thumbnailBytes,
    this.hasFullPhoto = false,
  });
  factory Item.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    String str(String key, [String fallback = '']) =>
        data[key] is String ? data[key] as String : fallback;
    final timestamp = data['createdAt'];
    final photo = data['photoBytes'];
    final thumbnail = data['thumbnailBytes'];
    return Item(id: doc.id, title: str('title', 'Untitled item'),
      type: str('type') == 'found' ? ItemType.found : ItemType.lost,
      category: str('category', 'Other'), location: str('location'),
      date: str('date'), description: str('description'),
      postedBy: str('postedBy', 'Student'), status: str('status', 'Active'),
      ownerId: str('ownerId'), contact: str('contact'), photoUrl: str('photoUrl'),
      photoPath: str('photoPath'),
      photoBytes: photo is Blob ? photo.bytes : null,
      thumbnailBytes: thumbnail is Blob ? thumbnail.bytes : null,
      hasFullPhoto: data['hasFullPhoto'] == true,
      createdAt: timestamp is Timestamp ? timestamp.toDate() : DateTime.fromMillisecondsSinceEpoch(0));
  }
  String get typeLabel => type == ItemType.lost ? 'Lost' : 'Found';
  bool get recovered => status == 'Recovered';
  IconData get icon => switch (category) {
    'Electronics' => Icons.devices_other,
    'Books' => Icons.menu_book_outlined,
    'Bags' => Icons.backpack_outlined,
    'Accessories' => Icons.watch_outlined,
    _ => Icons.inventory_2_outlined,
  };
}
