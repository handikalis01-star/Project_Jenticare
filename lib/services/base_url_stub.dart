/// Stub untuk platform tanpa dart:io (web).
/// Pada web, `ApiClient.baseUrl` dihitung dari `Uri.base`,
/// jadi fungsi ini tidak dipakai.
Future<String?> cariBaseUrlDefault() async => null;
