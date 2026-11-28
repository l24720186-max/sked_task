import 'package:flutter/material.dart';

/// Formato enriquecido para el contenido de las notas.
///
/// El texto se guarda como `String` plano con marcas ligeras, de modo que
/// las notas antiguas, el almacenamiento local y los respaldos JSON siguen
/// siendo compatibles:
///   **negrita**   *cursiva*   __subrayado__   ==resaltado==
///   - elemento de lista (al inicio de la línea)
///
/// Los formatos se aplican dentro de una misma línea.
enum NoteFormat { bold, italic, underline, highlight }

const Map<NoteFormat, String> noteFormatTokens = {
  NoteFormat.bold: '**',
  NoteFormat.underline: '__',
  NoteFormat.highlight: '==',
  NoteFormat.italic: '*',
};

const String _bulletPrefix = '- ';

class _Segment {
  final String text;
  final int start; // posición en el texto original
  final Set<NoteFormat> formats;
  final bool isMarker;
  final bool isBullet;

  const _Segment(
    this.text,
    this.start,
    this.formats, {
    this.isMarker = false,
    this.isBullet = false,
  });

  int get end => start + text.length;
}

bool _lineHasBullet(String line) =>
    line.startsWith(_bulletPrefix) || line.startsWith('• ');

/// Busca un cierre válido de [token] en [line] a partir de [from].
bool _hasClosing(String line, String token, int from) {
  var idx = line.indexOf(token, from);
  while (idx != -1) {
    if (token == '*') {
      final doubled =
          (idx + 1 < line.length && line[idx + 1] == '*') ||
          (idx > 0 && line[idx - 1] == '*');
      if (!doubled) return true;
      idx = line.indexOf(token, idx + 1);
      continue;
    }
    return true;
  }
  return false;
}

List<_Segment> _parse(String text) {
  final segments = <_Segment>[];
  final lines = text.split('\n');
  var offset = 0;

  for (var li = 0; li < lines.length; li++) {
    final line = lines[li];
    var i = 0;

    if (_lineHasBullet(line)) {
      segments.add(
        _Segment(line.substring(0, 2), offset, const {}, isBullet: true),
      );
      i = 2;
    }

    final active = <NoteFormat>{};
    final buffer = StringBuffer();
    var bufferStart = offset + i;

    void flush() {
      if (buffer.isEmpty) return;
      segments.add(_Segment(buffer.toString(), bufferStart, Set.of(active)));
      buffer.clear();
    }

    while (i < line.length) {
      NoteFormat? matched;
      for (final entry in noteFormatTokens.entries) {
        if (line.startsWith(entry.value, i)) {
          matched = entry.key;
          break;
        }
      }

      if (matched != null) {
        final token = noteFormatTokens[matched]!;
        final closes = active.contains(matched);
        final opens = !closes && _hasClosing(line, token, i + token.length);
        if (closes || opens) {
          flush();
          segments.add(
            _Segment(token, offset + i, Set.of(active), isMarker: true),
          );
          if (closes) {
            active.remove(matched);
          } else {
            active.add(matched);
          }
          i += token.length;
          bufferStart = offset + i;
          continue;
        }
        // Marca sin pareja: se trata como texto literal.
        buffer.write(token);
        i += token.length;
        continue;
      }

      buffer.write(line[i]);
      i++;
    }
    flush();

    offset += line.length;
    if (li < lines.length - 1) {
      segments.add(_Segment('\n', offset, const {}));
      offset += 1;
    }
  }
  return segments;
}

Color noteHighlightColor(ColorScheme scheme) =>
    scheme.brightness == Brightness.dark
    ? const Color(0xFFFFD54F).withValues(alpha: 0.32)
    : const Color(0xFFFFE066).withValues(alpha: 0.75);

TextStyle _styleFor(TextStyle base, Set<NoteFormat> formats, Color highlight) {
  var style = base;
  if (formats.contains(NoteFormat.bold)) {
    style = style.copyWith(fontWeight: FontWeight.w700);
  }
  if (formats.contains(NoteFormat.italic)) {
    style = style.copyWith(fontStyle: FontStyle.italic);
  }
  if (formats.contains(NoteFormat.underline)) {
    style = style.copyWith(decoration: TextDecoration.underline);
  }
  if (formats.contains(NoteFormat.highlight)) {
    style = style.copyWith(backgroundColor: highlight);
  }
  return style;
}

/// Construye los spans de lectura (sin marcas visibles).
TextSpan buildNoteDisplaySpan(String text, TextStyle base, ColorScheme scheme) {
  final highlight = noteHighlightColor(scheme);
  final children = <InlineSpan>[];
  for (final seg in _parse(text)) {
    if (seg.isMarker) continue;
    if (seg.isBullet) {
      children.add(
        TextSpan(
          text: '•  ',
          style: base.copyWith(
            color: scheme.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
      continue;
    }
    children.add(
      TextSpan(text: seg.text, style: _styleFor(base, seg.formats, highlight)),
    );
  }
  return TextSpan(style: base, children: children);
}

/// Texto plano sin marcas (para compartir o vistas previas sencillas).
String noteToPlainText(String text) {
  final sb = StringBuffer();
  for (final seg in _parse(text)) {
    if (seg.isMarker) continue;
    sb.write(seg.isBullet ? '• ' : seg.text);
  }
  return sb.toString();
}

/// Muestra el contenido de una nota con su formato aplicado.
class RichNoteText extends StatelessWidget {
  final String content;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow overflow;

  const RichNoteText(
    this.content, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow = TextOverflow.clip,
  });

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    return Text.rich(
      buildNoteDisplaySpan(content, base, Theme.of(context).colorScheme),
      maxLines: maxLines,
      overflow: overflow,
    );
  }
}

/// Controlador del editor: muestra el formato en vivo mientras se escribe
/// (las marcas quedan atenuadas) y ofrece las acciones de la barra de formato.
class RichNoteEditingController extends TextEditingController {
  RichNoteEditingController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final base = style ?? const TextStyle();
    final highlight = noteHighlightColor(scheme);
    final markerStyle = base.copyWith(
      color: scheme.onSurfaceVariant.withValues(alpha: 0.4),
      fontWeight: FontWeight.w400,
      fontStyle: FontStyle.normal,
      decoration: TextDecoration.none,
    );

    final children = <InlineSpan>[];
    for (final seg in _parse(text)) {
      if (seg.isMarker) {
        children.add(TextSpan(text: seg.text, style: markerStyle));
      } else if (seg.isBullet) {
        // Se mantiene la misma longitud para no desfasar el cursor.
        children.add(
          TextSpan(
            text: '•${seg.text.substring(1)}',
            style: base.copyWith(
              color: scheme.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
      } else {
        children.add(
          TextSpan(
            text: seg.text,
            style: _styleFor(base, seg.formats, highlight),
          ),
        );
      }
    }
    return TextSpan(style: base, children: children);
  }

  // ─── Continuación automática de listas al presionar Enter ────────────────

  @override
  set value(TextEditingValue newValue) {
    final old = super.value;
    final oldText = old.text;
    final newText = newValue.text;
    final sel = old.selection;

    final insertedNewline =
        sel.isValid &&
        sel.isCollapsed &&
        newText.length == oldText.length + 1 &&
        newValue.selection.isCollapsed &&
        newValue.selection.baseOffset == sel.baseOffset + 1 &&
        newText[sel.baseOffset] == '\n' &&
        newText.substring(0, sel.baseOffset) ==
            oldText.substring(0, sel.baseOffset);

    if (insertedNewline) {
      final pos = sel.baseOffset;
      final lineStart = oldText.lastIndexOf('\n', pos - 1) + 1;
      final currentLine = oldText.substring(lineStart, pos);
      if (_lineHasBullet(currentLine)) {
        if (currentLine.trim() == '-' || currentLine.trim() == '•') {
          // Elemento vacío: termina la lista.
          final text = oldText.replaceRange(lineStart, pos, '');
          super.value = TextEditingValue(
            text: text,
            selection: TextSelection.collapsed(offset: lineStart),
          );
          return;
        }
        final text = newText.replaceRange(pos + 1, pos + 1, _bulletPrefix);
        super.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(
            offset: pos + 1 + _bulletPrefix.length,
          ),
        );
        return;
      }
    }
    super.value = newValue;
  }

  // ─── Consultas para la barra de herramientas ─────────────────────────────

  TextSelection get _safeSelection => selection.isValid
      ? selection
      : TextSelection.collapsed(offset: text.length);

  Set<NoteFormat> get activeFormats {
    final sel = _safeSelection;
    final pos = sel.start;
    for (final seg in _parse(text)) {
      if (seg.isMarker || seg.isBullet || seg.text == '\n') continue;
      if (sel.isCollapsed) {
        if (pos > seg.start && pos <= seg.end) return seg.formats;
      } else if (seg.end > pos && seg.start < sel.end) {
        // Primer tramo de texto dentro de la selección (ignora las marcas).
        return seg.formats;
      }
    }
    return const {};
  }

  bool get isBulletActive {
    final pos = _safeSelection.start;
    final lineStart = pos == 0 ? 0 : text.lastIndexOf('\n', pos - 1) + 1;
    return _lineHasBullet(text.substring(lineStart));
  }

  // ─── Acciones de formato ─────────────────────────────────────────────────

  void toggleFormat(NoteFormat format) {
    final token = noteFormatTokens[format]!;
    final sel = _safeSelection;
    var start = sel.start;
    var end = sel.end;

    // Ignora espacios al final de la selección (doble clic suele incluirlos).
    while (end > start && text[end - 1] == ' ') {
      end--;
    }

    if (start == end) {
      // Sin selección: si el cursor está entre marcas vacías, las quita;
      // si no, inserta el par y coloca el cursor en medio.
      final around =
          start >= token.length &&
          text.startsWith(token, start) &&
          text.substring(start - token.length, start) == token;
      if (around) {
        value = TextEditingValue(
          text: text.replaceRange(
            start - token.length,
            start + token.length,
            '',
          ),
          selection: TextSelection.collapsed(offset: start - token.length),
        );
        return;
      }
      value = TextEditingValue(
        text: text.replaceRange(start, start, '$token$token'),
        selection: TextSelection.collapsed(offset: start + token.length),
      );
      return;
    }

    // Ya envuelto por fuera: lo quitamos.
    final wrappedOutside =
        start >= token.length &&
        text.substring(start - token.length, start) == token &&
        text.startsWith(token, end) &&
        !text.substring(start, end).contains('\n');
    if (wrappedOutside) {
      final newText = text
          .replaceRange(end, end + token.length, '')
          .replaceRange(start - token.length, start, '');
      value = TextEditingValue(
        text: newText,
        selection: TextSelection(
          baseOffset: start - token.length,
          extentOffset: end - token.length,
        ),
      );
      return;
    }

    // Procesa la selección línea por línea (el formato es por línea).
    final selected = text.substring(start, end);
    final lines = selected.split('\n');
    final lineStartsAtBol =
        start == 0 || text[start - 1] == '\n'; // primera línea al inicio

    bool isWrapped(String s) =>
        s.length >= token.length * 2 &&
        s.startsWith(token) &&
        s.endsWith(token);

    final contentLines = <int>[];
    for (var i = 0; i < lines.length; i++) {
      if (lines[i].trim().isNotEmpty) contentLines.add(i);
    }
    String stripBullet(String l, bool atBol) =>
        atBol && _lineHasBullet(l) ? l.substring(2) : l;

    final allWrapped = contentLines.every((i) {
      final atBol = i > 0 || lineStartsAtBol;
      return isWrapped(stripBullet(lines[i], atBol));
    });

    final result = <String>[];
    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      if (line.trim().isEmpty) {
        result.add(line);
        continue;
      }
      final atBol = i > 0 || lineStartsAtBol;
      final prefix = atBol && _lineHasBullet(line) ? line.substring(0, 2) : '';
      final body = line.substring(prefix.length);
      if (allWrapped) {
        result.add(
          prefix + body.substring(token.length, body.length - token.length),
        );
      } else {
        result.add('$prefix$token$body$token');
      }
    }
    final replacement = result.join('\n');
    value = TextEditingValue(
      text: text.replaceRange(start, end, replacement),
      selection: TextSelection(
        baseOffset: start,
        extentOffset: start + replacement.length,
      ),
    );
  }

  void toggleBulletList() {
    final sel = _safeSelection;
    final blockStart = sel.start == 0
        ? 0
        : text.lastIndexOf('\n', sel.start - 1) + 1;
    var blockEnd = text.indexOf('\n', sel.end);
    if (blockEnd == -1) blockEnd = text.length;

    final lines = text.substring(blockStart, blockEnd).split('\n');
    final nonEmpty = lines.where((l) => l.trim().isNotEmpty).toList();
    final removing =
        nonEmpty.isNotEmpty && nonEmpty.every((l) => _lineHasBullet(l));

    final updated = lines
        .map((l) {
          if (removing) return _lineHasBullet(l) ? l.substring(2) : l;
          if (_lineHasBullet(l)) return l;
          if (l.trim().isEmpty && lines.length > 1) return l;
          return '$_bulletPrefix$l';
        })
        .join('\n');

    final delta = updated.length - (blockEnd - blockStart);
    final collapsed = sel.isCollapsed;
    final newText = text.replaceRange(blockStart, blockEnd, updated);
    value = TextEditingValue(
      text: newText,
      selection: collapsed
          ? TextSelection.collapsed(
              offset: (sel.start + (removing ? -2 : 2)).clamp(
                blockStart,
                blockStart + updated.length,
              ),
            )
          : TextSelection(
              baseOffset: blockStart,
              extentOffset: blockEnd + delta,
            ),
    );
  }
}
