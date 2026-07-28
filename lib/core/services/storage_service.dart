/// Gère l'upload de fichiers (justificatifs de dépenses, logos, avatars).
/// Aujourd'hui : aucune implémentation réelle (retourne un chemin factice).
/// Plus tard : Supabase Storage (bucket `receipts`, `logos`, etc.)
class StorageService {
  Future<String> uploadFile({
    required String bucket,
    required String fileName,
    required List<int> bytes,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    // Plus tard : return await Supabase.instance.client.storage.from(bucket).upload(...)
    return 'local://$bucket/$fileName';
  }
}
