package com.example.kotatsu_flutter

import app.kotatsu.flutter_bridge.ParserBridge
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        ParserBridge.register(flutterEngine)
    }
}
