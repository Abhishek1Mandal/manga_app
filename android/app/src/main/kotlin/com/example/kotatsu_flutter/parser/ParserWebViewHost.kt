package com.example.kotatsu_flutter.parser

import android.content.Context
import android.os.Handler
import android.os.Looper
import android.webkit.WebResourceRequest
import android.webkit.WebResourceResponse
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlinx.coroutines.withContext
import org.json.JSONTokener
import org.koitharu.kotatsu.parsers.webview.InterceptedRequest
import org.koitharu.kotatsu.parsers.webview.InterceptionConfig
import java.util.concurrent.CopyOnWriteArrayList
import kotlin.coroutines.resume

/**
 * Hidden WebView host required by parser implementations that execute site JavaScript
 * or inspect browser network requests. Captured request bodies are unavailable through
 * Android's WebResourceRequest API; method and headers are preserved.
 */
internal class ParserWebViewHost(context: Context) {
    private val appContext = context.applicationContext

    val defaultUserAgent: String
        get() = runCatching { WebSettings.getDefaultUserAgent(appContext) }
            .getOrDefault("Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36")

    suspend fun evaluateJs(baseUrl: String, script: String, timeoutMs: Long): String? =
        withContext(Dispatchers.Main.immediate) {
            suspendCancellableCoroutine { continuation ->
                val handler = Handler(Looper.getMainLooper())
                val webView = WebView(appContext)
                webView.settings.javaScriptEnabled = true
                webView.settings.domStorageEnabled = true
                var finished = false

                fun cleanup() {
                    handler.removeCallbacksAndMessages(webView)
                    runCatching { webView.stopLoading() }
                    runCatching { webView.destroy() }
                }

                fun finish(value: String?) {
                    if (finished) return
                    finished = true
                    cleanup()
                    if (continuation.isActive) continuation.resume(value)
                }

                val timeout = Runnable { finish(null) }
                continuation.invokeOnCancellation {
                    handler.post { 
                        if (!finished) {
                            finished = true
                            cleanup()
                        }
                    }
                }

                webView.webViewClient = object : WebViewClient() {
                    override fun onPageFinished(view: WebView?, url: String?) {
                        super.onPageFinished(view, url)
                        if (finished) return
                        view?.evaluateJavascript(script) { raw ->
                            val decoded = runCatching { JSONTokener(raw).nextValue()?.toString() }
                                .getOrNull()
                                ?.takeUnless { it == "null" }
                            finish(decoded)
                        }
                    }
                }

                handler.postAtTime(timeout, webView, android.os.SystemClock.uptimeMillis() + timeoutMs)
                if (baseUrl.isBlank()) {
                    webView.loadDataWithBaseURL(
                        "https://manga-app.local/",
                        "<!doctype html><html><head></head><body></body></html>",
                        "text/html",
                        "UTF-8",
                        null,
                    )
                } else {
                    webView.loadUrl(baseUrl)
                }
            }
        }

    suspend fun intercept(url: String, config: InterceptionConfig): List<InterceptedRequest> =
        withContext(Dispatchers.Main.immediate) {
            suspendCancellableCoroutine { continuation ->
                val handler = Handler(Looper.getMainLooper())
                val webView = WebView(appContext)
                webView.settings.javaScriptEnabled = true
                webView.settings.domStorageEnabled = true
                val captured = CopyOnWriteArrayList<InterceptedRequest>()
                var finished = false

                fun cleanup() {
                    handler.removeCallbacksAndMessages(webView)
                    runCatching { webView.stopLoading() }
                    runCatching { webView.destroy() }
                }

                fun finish() {
                    if (finished) return
                    finished = true
                    val snapshot = captured.toList()
                    cleanup()
                    if (continuation.isActive) continuation.resume(snapshot)
                }

                continuation.invokeOnCancellation {
                    handler.post {
                        if (!finished) {
                            finished = true
                            cleanup()
                        }
                    }
                }

                webView.webViewClient = object : WebViewClient() {
                    override fun shouldInterceptRequest(
                        view: WebView?,
                        request: WebResourceRequest?,
                    ): WebResourceResponse? {
                        request ?: return null
                        val requestUrl = request.url.toString()
                        val patternMatches = config.urlPattern?.containsMatchIn(requestUrl) ?: true
                        if (patternMatches && filterAllows(config.filterScript, requestUrl)) {
                            if (captured.size < config.maxRequests) {
                                captured += InterceptedRequest(
                                    url = requestUrl,
                                    method = request.method ?: "GET",
                                    headers = request.requestHeaders ?: emptyMap(),
                                    timestamp = System.currentTimeMillis(),
                                    body = null,
                                )
                            }
                        }
                        return null
                    }

                    override fun onPageFinished(view: WebView?, pageUrl: String?) {
                        super.onPageFinished(view, pageUrl)
                        val pageScript = config.pageScript
                        if (!pageScript.isNullOrBlank() && view != null) {
                            view.evaluateJavascript(pageScript, null)
                        }
                    }
                }

                val timeout = Runnable { finish() }
                handler.postAtTime(timeout, webView, android.os.SystemClock.uptimeMillis() + config.timeoutMs)
                webView.loadUrl(url)
            }
        }

    suspend fun captureUrls(pageUrl: String, pattern: Regex, timeoutMs: Long): List<String> {
        return intercept(
            pageUrl,
            InterceptionConfig(timeoutMs = timeoutMs, urlPattern = pattern),
        ).map { it.url }.distinct()
    }

    private fun filterAllows(script: String?, url: String): Boolean {
        if (script.isNullOrBlank()) return true
        val includes = Regex("""url\.includes\(\s*(['"])(.*?)\1\s*\)""")
            .findAll(script)
            .map { it.groupValues[2] }
            .toList()
        if (includes.isEmpty()) return true
        return if (script.contains("||")) {
            includes.any { url.contains(it) }
        } else {
            includes.all { url.contains(it) }
        }
    }
}
