package app.kotatsu.flutter_bridge

import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Native boundary for the Kotatsu parser engine.
 *
 * This bridge currently exposes the capability contract only. The actual
 * Kotatsu parser runtime is a separate Kotlin/JVM library and requires a
 * MangaLoaderContext implementation plus its signed parser-bundle loader.
 * Do not report sources as available until that runtime is initialized.
 */
object ParserBridge {
    private const val CHANNEL = "app.kotatsu/parser"

    fun register(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call: MethodCall, result: MethodChannel.Result ->
                when (call.method) {
                    "capabilities" -> result.success(
                        mapOf(
                            "platform" to "android",
                            "parserIntegrated" to false,
                            "sourceCount" to 0,
                            "supportedOperations" to emptyList<String>(),
                            "message" to "Flutter source manager is installed. The Kotatsu parser runtime and signed bundle loader are not integrated yet."
                        )
                    )
                    "getSources", "search", "getMangaDetails", "getChapters", "getPageUrls" ->
                        result.error(
                            "PARSER_NOT_INTEGRATED",
                            "The Kotatsu parser runtime has not been connected yet.",
                            null
                        )
                    else -> result.notImplemented()
                }
            }
    }
}
