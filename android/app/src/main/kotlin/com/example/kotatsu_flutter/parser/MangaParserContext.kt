package com.example.kotatsu_flutter.parser

import android.content.Context
import android.graphics.BitmapFactory
import android.webkit.WebSettings
import kotlinx.coroutines.withTimeout
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Response
import okhttp3.ResponseBody.Companion.toResponseBody
import org.koitharu.kotatsu.parsers.MangaLoaderContext
import org.koitharu.kotatsu.parsers.MangaParser
import org.koitharu.kotatsu.parsers.ParsersBundle
import org.koitharu.kotatsu.parsers.bitmap.Bitmap
import org.koitharu.kotatsu.parsers.config.ConfigKey
import org.koitharu.kotatsu.parsers.config.MangaSourceConfig
import org.koitharu.kotatsu.parsers.core.ParsersBundleImpl
import org.koitharu.kotatsu.parsers.model.MangaSource
import org.koitharu.kotatsu.parsers.network.UserAgents
import org.koitharu.kotatsu.parsers.webview.InterceptedRequest
import org.koitharu.kotatsu.parsers.webview.InterceptionConfig
import java.io.ByteArrayOutputStream
import java.util.Locale
import kotlin.time.Duration.Companion.milliseconds

/**
 * Android host implementation of Kotatsu's parser contract.
 *
 * The parser library owns the actual site implementations. This class supplies
 * the Android capabilities those parsers expect: HTTP, cookies, WebView JS,
 * request capture, source config defaults and image bitmap transforms.
 */
internal class MangaParserContext(context: Context) : MangaLoaderContext() {
    private val webViewHost = ParserWebViewHost(context)
    override val cookieJar = ParserCookieJar()
    override val httpClient: OkHttpClient = OkHttpClient.Builder()
        .cookieJar(cookieJar)
        .followRedirects(true)
        .followSslRedirects(true)
        .build()

    fun dispose() {
        httpClient.dispatcher.executorService.shutdown()
        httpClient.connectionPool.evictAll()
    }

    @OptIn(org.koitharu.kotatsu.parsers.DirectParsersAccess::class)
    override val parsers: ParsersBundle
        get() = ParsersBundleImpl

    private val defaultConfig = object : MangaSourceConfig {
        override fun <T> get(key: ConfigKey<T>): T = key.defaultValue
    }

    override suspend fun evaluateJs(script: String): String? =
        evaluateJs("", script, 15_000L)

    override suspend fun evaluateJs(baseUrl: String, script: String, timeout: Long): String? =
        withTimeout(timeout) {
            webViewHost.evaluateJs(baseUrl, script, timeout)
        }

    override fun getConfig(source: MangaSource): MangaSourceConfig = defaultConfig

    override fun getDefaultUserAgent(): String = webViewHost.defaultUserAgent
        .ifBlank { UserAgents.FIREFOX_MOBILE }

    override fun getPreferredLocales(): List<Locale> = listOf(Locale.getDefault())

    override fun redrawImageResponse(response: Response, redraw: (image: Bitmap) -> Bitmap): Response {
        val body = response.body ?: return response
        val decoded = body.byteStream().use { BitmapFactory.decodeStream(it) }
            ?: throw IllegalStateException("Parser image response could not be decoded")
        val mutable = if (decoded.isMutable) decoded else decoded.copy(
            android.graphics.Bitmap.Config.ARGB_8888,
            true,
        ).also { decoded.recycle() }
        val input = AndroidParserBitmap(mutable)
        val output = try {
            redraw(input) as AndroidParserBitmap
        } catch (error: Throwable) {
            input.close()
            throw error
        }
        val bytes = ByteArrayOutputStream()
        output.native.compress(android.graphics.Bitmap.CompressFormat.PNG, 100, bytes)
        if (output !== input) input.close()
        output.close()
        return response.newBuilder()
            .body(bytes.toByteArray().toResponseBody("image/png".toMediaType()))
            .build()
    }

    override fun createBitmap(width: Int, height: Int): Bitmap {
        require(width > 0 && height > 0) { "Bitmap dimensions must be positive" }
        return AndroidParserBitmap(
            android.graphics.Bitmap.createBitmap(
                width,
                height,
                android.graphics.Bitmap.Config.ARGB_8888,
            ),
        )
    }

    override suspend fun interceptWebViewRequests(
        url: String,
        interceptorScript: String,
        timeout: Long,
    ): List<InterceptedRequest> = webViewHost.intercept(
        url,
        InterceptionConfig(timeoutMs = timeout, filterScript = interceptorScript),
    )

    override suspend fun interceptWebViewRequests(
        url: String,
        config: InterceptionConfig,
    ): List<InterceptedRequest> = webViewHost.intercept(url, config)

    override suspend fun captureWebViewUrls(
        pageUrl: String,
        urlPattern: Regex,
        timeout: Long,
    ): List<String> = webViewHost.captureUrls(pageUrl, urlPattern, timeout)
}
