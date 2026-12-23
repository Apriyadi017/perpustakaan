import 'package:firebase_core/firebase_core.dart';

/// Konfigurasi proyek Firebase. Isi dengan nilai dari google-services.json
/// (lihat FIREBASE_SETUP.md).
const firebaseOptions = FirebaseOptions(
  apiKey: 'ISI_API_KEY', // client > api_key > current_key
  appId: 'ISI_APP_ID', // client > client_info > mobilesdk_app_id
  messagingSenderId: 'ISI_SENDER_ID', // project_info > project_number
  projectId: 'ISI_PROJECT_ID', // project_info > project_id
);
