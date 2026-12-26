package com.example.kotatsu_flutter.parser

import okhttp3.Cookie
import okhttp3.CookieJar
import okhttp3.HttpUrl
import java.util.concurrent.ConcurrentHashMap

/**
 * Process-persistent cookie jar for parser HTTP sessions.
 * Cookies are scoped by domain and expired cookies are discarded on access.
 */
internal class ParserCookieJar : CookieJar {
    private val cookies = ConcurrentHashMap<String, List<Cookie>>()

    override fun saveFromResponse(url: HttpUrl, cookies: List<Cookie>) {
        val now = System.currentTimeMillis()
        val current = this.cookies[url.host].orEmpty()
            .filter { it.expiresAt > now }
            .associateBy { "${it.name}|${it.domain}|${it.path}" }
            .toMutableMap()

        cookies.forEach { cookie ->
            val key = "${cookie.name}|${cookie.domain}|${cookie.path}"
            if (cookie.expiresAt <= now) current.remove(key) else current[key] = cookie
        }
        this.cookies[url.host] = current.values.toList()
    }

    override fun loadForRequest(url: HttpUrl): List<Cookie> {
        val now = System.currentTimeMillis()
        val result = mutableListOf<Cookie>()
        cookies.entries.removeIf { entry ->
            val valid = entry.value.filter { it.expiresAt > now }
            if (valid.isEmpty()) true else {
                cookies[entry.key] = valid
                false
            }
        }
        cookies.values.flatten().forEach { cookie ->
            if (cookie.matches(url)) result += cookie
        }
        return result
    }
}
