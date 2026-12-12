/// Uploads the sample places, companies, hotels and reviews to the database.
/// Used once from Settings (debug builds only) to fill a new Firebase project.
abstract class SampleDataUploader {
  /// Returns how many documents were written.
  Future<int> upload();
}
