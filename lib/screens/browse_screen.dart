import 'package:flutter/material.dart';
import '../models/item.dart';
import '../widgets/common.dart';
import '../widgets/report_feed.dart';
import 'item_details_screen.dart';

class BrowseScreen extends StatefulWidget {
  const BrowseScreen({super.key});
  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}
class _BrowseScreenState extends State<BrowseScreen> {
  String _query = '', _type = 'All', _category = 'All', _sort = 'Newest first';
  final _search = TextEditingController();
  @override
  void dispose() { _search.dispose(); super.dispose(); }
  Widget _pills(List<String> options, String selected, ValueChanged<String> select) => Wrap(
    spacing: 8, runSpacing: 5, children: [
      for (final option in options) ChoiceChip(label: Text(option),
        selected: selected == option, onSelected: (_) => select(option)),
    ],
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: blueAppBar('Explore'),
    body: ContentWidth(maxWidth: 1100, child: ListView(padding: const EdgeInsets.all(20), children: [
      const ScreenTitle('Browse campus reports'),
      AppField(hint: 'Search name, location, description…', icon: Icons.search, controller: _search,
        suffix: IconButton(tooltip: 'Clear search', onPressed: () { _search.clear(); setState(() => _query = ''); }, icon: const Icon(Icons.close)),
        onChanged: (v) => setState(() => _query = v.trim().toLowerCase())),
      _pills(['All', 'Lost', 'Found', 'Recovered'], _type, (v) => setState(() => _type = v)),
      const SizedBox(height: 12),
      _pills(['All', ...itemCategories], _category, (v) => setState(() => _category = v)),
      const SizedBox(height: 16),
      DropdownButtonFormField<String>(initialValue: _sort, decoration: const InputDecoration(
        labelText: 'Sort reports', prefixIcon: Icon(Icons.sort)),
        items: ['Newest first','Oldest first','Name A–Z'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
        onChanged: (v) { if (v != null) setState(() => _sort = v); }),
      const SizedBox(height: 20),
      ReportFeed(builder: (context, all) {
        final items = all.where((i) {
          final typeMatch = _type == 'Recovered' ? i.recovered
            : !i.recovered && (_type == 'All' || _type == i.typeLabel);
          return typeMatch && (_category == 'All' || _category == i.category)
            && '${i.title} ${i.location} ${i.category} ${i.description}'.toLowerCase().contains(_query);
        }).toList();
        items.sort((a,b) => _sort == 'Oldest first' ? a.createdAt.compareTo(b.createdAt) :
          _sort == 'Name A–Z' ? a.title.toLowerCase().compareTo(b.title.toLowerCase()) : b.createdAt.compareTo(a.createdAt));
        if (items.isEmpty) return const EmptyPanel(icon: Icons.search_off, title: 'No matching reports',
          description: 'Try changing the search or filters.');
        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SmallText('${items.length} matching reports'), const SizedBox(height: 8),
          ItemGrid(items: items, onItemTap: (i) => openItem(context, i)),
        ]);
      }),
    ])),
  );
}
