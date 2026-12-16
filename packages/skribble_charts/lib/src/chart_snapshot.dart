import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:skribble_charts/src/chart_data.dart';

/// Base class for internal read-only list views without copying backing storage.
abstract base class WiredChartUnmodifiableListBase<E> extends ListBase<E> {
  Never _unsupported() =>
      throw UnsupportedError('Cannot modify an unmodifiable list');

  @override
  set length(int newLength) => _unsupported();

  @override
  void operator []=(int index, E value) => _unsupported();

  @override
  void add(E element) => _unsupported();

  @override
  void addAll(Iterable<E> iterable) => _unsupported();

  @override
  void clear() => _unsupported();

  @override
  void fillRange(int start, int end, [E? fill]) => _unsupported();

  @override
  void insert(int index, E element) => _unsupported();

  @override
  void insertAll(int index, Iterable<E> iterable) => _unsupported();

  @override
  bool remove(Object? element) => _unsupported();

  @override
  E removeAt(int index) => _unsupported();

  @override
  E removeLast() => _unsupported();

  @override
  void removeRange(int start, int end) => _unsupported();

  @override
  void removeWhere(bool Function(E element) test) => _unsupported();

  @override
  void replaceRange(int start, int end, Iterable<E> newContents) =>
      _unsupported();

  @override
  void retainWhere(bool Function(E element) test) => _unsupported();

  @override
  void setAll(int index, Iterable<E> iterable) => _unsupported();

  @override
  void setRange(
    int start,
    int end,
    Iterable<E> iterable, [
    int skipCount = 0,
  ]) => _unsupported();

  @override
  void shuffle([Object? random]) => _unsupported();

  @override
  void sort([int Function(E a, E b)? compare]) => _unsupported();
}

/// Persistent immutable chunked list supporting near-constant-time [append].
///
/// Chunks hold at most 256 elements, so appending copies at most one 256-entry
/// chunk and the chunk index table while leaving all earlier snapshots intact.
@internal
final class WiredChartChunkedList<E> extends WiredChartUnmodifiableListBase<E> {
  WiredChartChunkedList._(
    this._chunks,
    this._length, {
    this.parentPrefix,
    this.appendedValue,
  });

  /// Creates an empty chunked list.
  factory WiredChartChunkedList.empty() => WiredChartChunkedList._(const [], 0);

  /// Creates an immutable chunked list from elements in [source] up to [end].
  factory WiredChartChunkedList.fromSlice(List<E> source, int end) {
    if (end <= 0) return WiredChartChunkedList.empty();
    final chunkCount = (end + _chunkMask) >> _chunkShift;
    final chunks = List<List<E>>.generate(chunkCount, (chunkIndex) {
      final start = chunkIndex << _chunkShift;
      final stop = start + _chunkSize < end ? start + _chunkSize : end;
      return List<E>.generate(
        stop - start,
        (offset) => source[start + offset],
        growable: false,
      );
    }, growable: false);
    return WiredChartChunkedList._(chunks, end);
  }

  static const int _chunkShift = 8;
  static const int _chunkSize = 1 << _chunkShift;
  static const int _chunkMask = _chunkSize - 1;

  final List<List<E>> _chunks;
  final int _length;

  /// Weak reference to the immediately preceding chunked prefix when this list
  /// was created via [append], allowing incremental caches to advance by one
  /// entry without retaining obsolete snapshots.
  final WeakReference<WiredChartChunkedList<E>>? parentPrefix;

  /// The element appended to [parentPrefix] to form this list, if any.
  final E? appendedValue;

  @override
  int get length => _length;

  @override
  E operator [](int index) {
    RangeError.checkValidIndex(index, this);
    return _chunks[index >> _chunkShift][index & _chunkMask];
  }

  /// Returns a new immutable list with [value] appended at the end.
  WiredChartChunkedList<E> append(E value) {
    final parent = WeakReference<WiredChartChunkedList<E>>(this);
    if (_length == 0) {
      return WiredChartChunkedList._(
        <List<E>>[
          <E>[value],
        ],
        1,
        parentPrefix: parent,
        appendedValue: value,
      );
    }

    final lastChunkIndex = _chunks.length - 1;
    final lastChunk = _chunks[lastChunkIndex];
    if (lastChunk.length < _chunkSize) {
      final nextLastChunk = List<E>.generate(
        lastChunk.length + 1,
        (i) => i < lastChunk.length ? lastChunk[i] : value,
        growable: false,
      );
      final nextChunks = List<List<E>>.of(_chunks, growable: false)
        ..[lastChunkIndex] = nextLastChunk;
      return WiredChartChunkedList._(
        nextChunks,
        _length + 1,
        parentPrefix: parent,
        appendedValue: value,
      );
    }

    final nextChunks = List<List<E>>.generate(
      _chunks.length + 1,
      (i) => i < _chunks.length ? _chunks[i] : <E>[value],
      growable: false,
    );
    return WiredChartChunkedList._(
      nextChunks,
      _length + 1,
      parentPrefix: parent,
      appendedValue: value,
    );
  }
}

/// Zero-copy immutable list pairing an immutable [prefix] with one [tail] item.
@internal
final class WiredChartTailList<E> extends WiredChartUnmodifiableListBase<E> {
  /// Creates an immutable view of `[...prefix, tail]`.
  WiredChartTailList(this.prefix, this.tail);

  /// Immutable elements preceding [tail].
  final List<E> prefix;

  /// Final element at index `prefix.length`.
  final E tail;

  @override
  int get length => prefix.length + 1;

  @override
  E operator [](int index) {
    if (index == prefix.length) return tail;
    return prefix[index];
  }
}

/// Immutable candle snapshot backed by a persistent [prefix] and active [tail].
///
/// Replacing the newest live candle shares [prefix] in O(1) without copying
/// historical candles, letting indicator caches reuse finalized prefix state.
@internal
final class ChartCandleSnapshot
    extends WiredChartUnmodifiableListBase<WiredChartCandle> {
  ChartCandleSnapshot._(this.prefix, this.tail);

  /// Creates an empty snapshot.
  factory ChartCandleSnapshot.empty() =>
      ChartCandleSnapshot._(WiredChartChunkedList.empty(), null);

  /// Creates a snapshot from an ordered list of [candles].
  factory ChartCandleSnapshot.fromList(List<WiredChartCandle> candles) {
    if (candles.isEmpty) return ChartCandleSnapshot.empty();
    final prefix = WiredChartChunkedList<WiredChartCandle>.fromSlice(
      candles,
      candles.length - 1,
    );
    return ChartCandleSnapshot._(prefix, candles.last);
  }

  /// Immutable finalized candles `0 .. length - 2`.
  final WiredChartChunkedList<WiredChartCandle> prefix;

  /// The trailing candle at `length - 1`, or `null` when empty.
  final WiredChartCandle? tail;

  @override
  int get length => tail == null ? 0 : prefix.length + 1;

  @override
  WiredChartCandle operator [](int index) {
    final activeTail = tail;
    if (activeTail == null) {
      throw RangeError.index(index, this, 'index');
    }
    if (index == prefix.length) return activeTail;
    return prefix[index];
  }

  /// Returns a new immutable snapshot with the trailing candle replaced in O(1).
  ChartCandleSnapshot withReplacedTail(WiredChartCandle nextTail) {
    assert(tail != null, 'Cannot replace tail on an empty snapshot');
    return ChartCandleSnapshot._(prefix, nextTail);
  }

  /// Returns a new immutable snapshot with [nextTail] appended at the end.
  ChartCandleSnapshot withAppended(WiredChartCandle nextTail) {
    final previousTail = tail;
    if (previousTail == null) {
      return ChartCandleSnapshot._(WiredChartChunkedList.empty(), nextTail);
    }
    return ChartCandleSnapshot._(prefix.append(previousTail), nextTail);
  }
}
