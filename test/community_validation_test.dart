import 'package:flutter_test/flutter_test.dart';
import 'package:campusfind/models/item.dart';
import 'package:campusfind/services/input_validation.dart';
import 'package:campusfind/services/match_service.dart';

Item sample(String id, ItemType type, {String category = 'Electronics',
  String title = 'Black Dell laptop', String location = 'Central Library',
  String status = 'Active', String? owner}) => Item(id: id, title: title,
    type: type, category: category, location: location, date: 'Dec 22, 2026',
    description: 'Black laptop with stickers', postedBy: 'Test Student',
    status: status, ownerId: owner ?? id, contact: '', photoUrl: '',
    photoPath: '', createdAt: DateTime(2026,12,22));

void main() {
  test('optional contact validates Pakistani mobile numbers and emails', () {
    expect(InputValidation.contact(''), isNull);
    expect(InputValidation.contact('03001234567'), isNull);
    expect(InputValidation.contact('+92 300 1234567'), isNull);
    expect(InputValidation.normalizedContact('+92 300 1234567'), '03001234567');
    expect(InputValidation.contact('0300123456'), isNotNull);
    expect(InputValidation.contact('030012345678'), isNotNull);
    expect(InputValidation.contact('02101234567'), isNotNull);
    expect(InputValidation.contact('person@example.com'), isNull);
    expect(InputValidation.contact('person@'), isNotNull);
    expect(InputValidation.description('short'), isNotNull);
    expect(InputValidation.description('A black Dell laptop'), isNull);
  });
  test('matches opposite active type, same category, other owner', () {
    final source = sample('lost', ItemType.lost);
    final good = sample('found', ItemType.found);
    final results = MatchService.suggest(source, [
      source, good, sample('anotherlost', ItemType.lost),
      sample('book', ItemType.found, category:'Books'),
      sample('recovered', ItemType.found,status:'Recovered'),
      sample('sameowner',ItemType.found,owner:'lost'),
    ]);
    expect(results.map((v) => v.item.id), ['found']);
    expect(results.single.reasons, contains('Similar location'));
  });
}
