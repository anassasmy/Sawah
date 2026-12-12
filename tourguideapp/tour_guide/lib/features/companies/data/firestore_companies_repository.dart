import 'package:cloud_firestore/cloud_firestore.dart';

import 'company.dart';

/// Reads trip companies from the Firestore collection "companies".
/// Each document is one Company with its trips inside (see Company.toJson).
class FirestoreCompaniesRepository implements CompaniesRepository {
  FirestoreCompaniesRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<Company>> getCompanies(String countryId) async {
    final snapshot =
        await _firestore.collection('companies').where('countryId', isEqualTo: countryId).get();
    final companies = <Company>[];
    for (final doc in snapshot.docs) {
      // The document id is the company id; a broken document is skipped.
      try {
        companies.add(Company.fromJson({...doc.data(), 'id': doc.id}));
      } catch (_) {
        // Skip this document and keep the rest.
      }
    }
    return companies;
  }
}
