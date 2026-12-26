package com.example.kotatsu_flutter.parser

import android.graphics.Bitmap as NativeBitmap
import android.graphics.Canvas
import android.graphics.Rect as NativeRect
import org.koitharu.kotatsu.parsers.bitmap.Bitmap
import org.koitharu.kotatsu.parsers.bitmap.Rect

internal class AndroidParserBitmap(
    internal val native: NativeBitmap,
) : Bitmap, AutoCloseable {
    private val canvas by lazy(LazyThreadSafetyMode.NONE) { Canvas(native) }

    override val width: Int get() = native.width
    override val height: Int get() = native.height

    override fun drawBitmap(sourceBitmap: Bitmap, src: Rect, dst: Rect) {
        val source = (sourceBitmap as AndroidParserBitmap).native
        canvas.drawBitmap(
            source,
            NativeRect(src.left, src.top, src.right, src.bottom),
            NativeRect(dst.left, dst.top, dst.right, dst.bottom),
            null,
        )
    }

    override fun close() {
        if (!native.isRecycled) native.recycle()
    }
}
