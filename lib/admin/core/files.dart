/// Downloading and picking files, and turning pictures into WebP.
/// The admin panel runs in the browser; on phones these do nothing.
library;

export 'files_stub.dart' if (dart.library.js_interop) 'files_web.dart';
