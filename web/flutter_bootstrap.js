{{flutter_js}}
{{flutter_build_config}}

// Start the app straight away. Flutter's default bootstrap first registers
// its service worker (deprecated: it only unregisters itself) and waits for
// it, which held up every first visit by about 3 seconds. Caching is left to
// the web server's HTTP cache headers instead (see README).
_flutter.loader.load();
