package com.example.kotatsu_flutter.parser

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.cancel
import kotlinx.coroutines.withContext
import org.koitharu.kotatsu.parsers.MangaParser
import org.koitharu.kotatsu.parsers.model.Manga
import org.koitharu.kotatsu.parsers.model.MangaChapter
import org.koitharu.kotatsu.parsers.model.MangaListFilter
import org.koitharu.kotatsu.parsers.model.ParserMangaSource
import okhttp3.Request
import java.util.concurrent.ConcurrentHashMap

/**
 * MethodChannel facade over the real Kotatsu parser library.
 *
 * All parser/network work runs off the UI thread. Only primitive maps,
 * lists and strings cross the Flutter platform channel.
 */
internal class MangaParserBridge(context: Context) {
    companion object {
        private const val CHANNEL = "app.kotatsu/parser"
    }

    private val parserContext = MangaParserContext(context)
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private val mangaCache = ConcurrentHashMap<String, Manga>()
    private val chapterCache = ConcurrentHashMap<String, MangaChapter>()
    private var channel: MethodChannel? = null

    fun register(engine: FlutterEngine) {
        channel = MethodChannel(engine.dartExecutor.binaryMessenger, CHANNEL)
            .also { it.setMethodCallHandler(::onMethodCall) }
    }

    fun dispose() {
        channel?.setMethodCallHandler(null)
        channel = null
        scope.cancel()
        parserContext.dispose()
        mangaCache.clear()
        chapterCache.clear()
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val arguments = call.arguments as? Map<*, *> ?: emptyMap<Any, Any>()
        scope.launch {
            try {
                val value = handle(call.method, arguments)
                withContext(Dispatchers.Main) { result.success(value) }
            } catch (error: Throwable) {
                withContext(Dispatchers.Main) {
                    result.error(
                        error::class.java.simpleName.ifBlank { "PARSER_ERROR" },
                        error.message ?: "Parser operation failed",
                        null,
                    )
                }
            }
        }
    }

    private suspend fun handle(method: String, args: Map<*, *>): Any? {
        return when (method) {
            "capabilities" -> {
                val bundle = parserContext.parsers
                mapOf(
                    "platform" to "android",
                    "parserIntegrated" to true,
                    "sourceCount" to bundle.sources.size,
                    "parserVersion" to bundle.version,
                    "parserRevision" to bundle.revision,
                    "parserApiVersion" to bundle.apiVersion,
                    "supportedOperations" to listOf(
                        "getSources",
                        "search",
                        "getMangaDetails",
                        "getChapters",
                        "getPageUrls",
                        "loadImage",
                    ),
                    "message" to "Kotatsu parser library is loaded. Source search is available per source.",
                )
            }

            "getSources" -> parserContext.parsers.sources.map(::sourceToMap)

            "search" -> {
                val page = (args["page"] as? Number)?.toInt()?.coerceAtLeast(1) ?: 1
                val limit = (args["limit"] as? Number)?.toInt()?.coerceIn(1, 100) ?: 20
                search(
                    sourceId = args["sourceId"]?.toString(),
                    query = args["query"]?.toString().orEmpty(),
                    offset = (page - 1) * limit,
                    limit = limit,
                )
            }

            "getMangaDetails" -> getMangaDetails(
                sourceId = args["sourceId"]?.toString().orEmpty(),
                mangaId = args["mangaId"]?.toString().orEmpty(),
            )

            "getChapters" -> getChapters(
                sourceId = args["sourceId"]?.toString().orEmpty(),
                mangaId = args["mangaId"]?.toString().orEmpty(),
            )

            "getPageUrls" -> getPageUrls(
                sourceId = args["sourceId"]?.toString().orEmpty(),
                chapterId = args["chapterId"]?.toString().orEmpty(),
            )

            "loadImage" -> loadImage(
                sourceId = args["sourceId"]?.toString().orEmpty(),
                url = args["url"]?.toString().orEmpty(),
            )

            else -> throw NotImplementedError("Unknown parser method: $method")
        }
    }

    private suspend fun search(
        sourceId: String?,
        query: String,
        offset: Int,
        limit: Int,
    ): List<Map<String, Any?>> {
        require(sourceId.isNullOrBlank().not()) {
            "Select a manga source before searching. Cross-source search will be added after per-source validation."
        }
        require(query.isNotBlank()) { "Enter a manga title to search." }
        val source = requireSource(sourceId!!)
        check(!source.isBroken) { "This source is marked as broken by the parser library." }

        val parser = parserContext.newParserInstance(source)
        val order = parser.availableSortOrders.first()
        val results = parser.getList(offset, order, MangaListFilter(query = query))
            .take(limit)
        results.forEach { mangaCache[mangaKey(source.name, it.id.toString())] = it }
        return results.map(::mangaToMap)
    }

    private suspend fun getMangaDetails(sourceId: String, mangaId: String): Map<String, Any?> {
        val source = requireSource(sourceId)
        val parser = parserContext.newParserInstance(source)
        val manga = mangaCache[mangaKey(sourceId, mangaId)]
            ?: throw NoSuchElementException("Manga not found in this session. Search the source again.")
        val details = parser.getDetails(manga)
        mangaCache[mangaKey(sourceId, mangaId)] = details
        details.chapters.orEmpty().forEach { chapter ->
            chapterCache[chapterKey(sourceId, chapter.id.toString())] = chapter
        }
        return mangaToMap(details)
    }

    private suspend fun getChapters(sourceId: String, mangaId: String): List<Map<String, Any?>> {
        val source = requireSource(sourceId)
        val parser = parserContext.newParserInstance(source)
        val manga = mangaCache[mangaKey(sourceId, mangaId)]
            ?: throw NoSuchElementException("Manga not found in this session. Search the source again.")
        val details = parser.getDetails(manga)
        mangaCache[mangaKey(sourceId, mangaId)] = details
        val chapters = details.chapters.orEmpty()
        chapters.forEach { chapter ->
            chapterCache[chapterKey(sourceId, chapter.id.toString())] = chapter
        }
        return chapters.map(::chapterToMap)
    }

    private suspend fun getPageUrls(sourceId: String, chapterId: String): List<String> {
        val source = requireSource(sourceId)
        val parser = parserContext.newParserInstance(source)
        val chapter = chapterCache[chapterKey(sourceId, chapterId)]
            ?: throw NoSuchElementException("Chapter not found in this session. Open manga details again.")
        return parser.getPages(chapter).map { page -> parser.getPageUrl(page) }
    }


    private fun loadImage(sourceId: String, url: String): ByteArray {
        require(url.startsWith("https://") || url.startsWith("http://")) {
            "Only HTTP image URLs can be loaded by the parser image client."
        }
        val source = requireSource(sourceId)
        val parser = parserContext.newParserInstance(source)
        val client = parserContext.httpClient.newBuilder()
            .addInterceptor(parser)
            .build()
        val request = Request.Builder()
            .url(url)
            .headers(parser.getRequestHeaders())
            .get()
            .build()
        client.newCall(request).execute().use { response ->
            if (!response.isSuccessful) {
                throw java.io.IOException("Image request failed with HTTP ${response.code}")
            }
            return response.body?.bytes()
                ?: throw java.io.IOException("Image response was empty")
        }
    }

    private fun requireSource(sourceId: String): ParserMangaSource {
        return parserContext.parsers.findSource(sourceId)
            ?: throw NoSuchElementException("Manga source '$sourceId' is not present in this parser version.")
    }

    private fun sourceToMap(source: ParserMangaSource): Map<String, Any?> = mapOf(
        "id" to source.name,
        "name" to source.title,
        "language" to source.locale,
        "contentType" to source.contentType.name.lowercase(),
        "isBroken" to source.isBroken,
        "isEnabled" to !source.isBroken,
    )

    private fun mangaToMap(manga: Manga): Map<String, Any?> = mapOf(
        "id" to manga.id.toString(),
        "sourceId" to manga.source.name,
        "title" to manga.title,
        "url" to manga.url,
        "publicUrl" to manga.publicUrl,
        "coverUrl" to manga.coverUrl,
        "largeCoverUrl" to manga.largeCoverUrl,
        "description" to manga.description,
        "authors" to manga.authors.toList(),
        "tags" to manga.tags.map { it.title },
        "rating" to manga.rating.toDouble(),
        "status" to manga.state?.name,
        "contentRating" to manga.contentRating?.name,
        "chapterCount" to (manga.chapters?.size ?: 0),
    )

    private fun chapterToMap(chapter: MangaChapter): Map<String, Any?> = mapOf(
        "id" to chapter.id.toString(),
        "sourceId" to chapter.source.name,
        "title" to chapter.title,
        "number" to chapter.number.toDouble(),
        "volume" to chapter.volume,
        "url" to chapter.url,
        "scanlator" to chapter.scanlator,
        "uploadDate" to chapter.uploadDate,
        "branch" to chapter.branch,
    )

    private fun mangaKey(sourceId: String, mangaId: String) = "$sourceId:$mangaId"
    private fun chapterKey(sourceId: String, chapterId: String) = "$sourceId:$chapterId"
}
