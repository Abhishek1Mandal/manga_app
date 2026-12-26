enum ReaderMode { standard, rightToLeft, vertical, webtoon }

class ReaderSettings {
  const ReaderSettings({
    this.mode = ReaderMode.standard,
    this.cropBorders = false,
    this.keepScreenOn = true,
    this.volumeKeysPaging = false,
    this.pageGap = 4,
  });

  final ReaderMode mode;
  final bool cropBorders;
  final bool keepScreenOn;
  final bool volumeKeysPaging;
  final double pageGap;
}
