package com.example.kotatsu_flutter

import com.example.kotatsu_flutter.parser.MangaParserBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var parserBridge: MangaParserBridge? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        parserBridge = MangaParserBridge(this).also {
            it.register(flutterEngine)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        parserBridge?.dispose()
        parserBridge = null
        super.cleanUpFlutterEngine(flutterEngine)
    }
}
