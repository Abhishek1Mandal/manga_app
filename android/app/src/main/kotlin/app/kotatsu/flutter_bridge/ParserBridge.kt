package app.kotatsu.flutter_bridge

import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Parser boundary placeholder.
 *
 * Do not add parser calls until the kotatsu-parsers-redo API, lifecycle,
 * thread-safety, signing and licensing have been reviewed. The bridge must
 * return serializable DTOs only; Kotlin parser objects must never cross the
 * platform channel.
 */
object ParserBridge {
    private const val CHANNEL = "app.kotatsu/parser"

    fun register(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "capabilities" -> result.success(
                        mapOf(
                            "platform" to "android",
                            "parserIntegrated" to false,
                            "supportedOperations" to emptyList<String>()
                        )
                    )
                    else -> result.notImplemented()
                }
            }
    }
}
