#!/usr/bin/env python3
"""merge_bilingual_srt.py — Merge zh-TW + EN SRT into bilingual SRT.

Usage:
    python merge_bilingual_srt.py <zh.srt> <en.srt> <output.srt>

The output SRT will have Chinese as the main line and English as the second line,
sharing the same timestamp (from the Chinese SRT).
"""

import sys
import re


def parse_srt(path):
    """Parse an SRT file into a list of (index, time_range, text) tuples."""
    with open(path, 'r', encoding='utf-8') as f:
        content = f.read()

    blocks = content.strip().split('\n\n')
    entries = []
    for block in blocks:
        lines = block.strip().split('\n')
        if len(lines) >= 3:
            idx = lines[0].strip()
            time_range = lines[1].strip()
            text = '\n'.join(lines[2:]).strip()
            entries.append((idx, time_range, text))
    return entries


def parse_srt_time(time_str):
    """Parse SRT time string '00:01:23,456' -> total milliseconds."""
    m = re.match(r'(\d+):(\d+):(\d+)[,.](\d+)', time_str)
    if not m:
        return 0
    h, mi, s, ms = int(m.group(1)), int(m.group(2)), int(m.group(3)), int(m.group(4))
    # ms could be 2 or 3 digits
    if ms < 100:
        ms *= 10
    return h * 3600000 + mi * 60000 + s * 1000 + ms


def time_diff_ms(t1, t2):
    """Return absolute difference in ms between two SRT time ranges.

    Each is 'start --> end' format. Returns max of start diff and end diff.
    """
    s1, e1 = t1.split(' --> ')
    s2, e2 = t2.split(' --> ')
    return max(abs(parse_srt_time(s1) - parse_srt_time(s2)),
               abs(parse_srt_time(e1) - parse_srt_time(e2)))


def merge_bilingual(zh_entries, en_entries, max_time_diff_ms=500):
    """Merge zh-TW and EN SRT entries, using Chinese timestamps.

    Args:
        zh_entries: List of (index, time_range, text) for Chinese
        en_entries: List of (index, time_range, text) for English
        max_time_diff_ms: Warn if timestamps differ more than this

    Returns:
        List of merged SRT block strings
    """
    merged = []
    warnings = 0
    min_len = min(len(zh_entries), len(en_entries))

    for i in range(min_len):
        z_idx, z_time, z_text = zh_entries[i]
        e_idx, e_time, e_text = en_entries[i]

        diff = time_diff_ms(z_time, e_time)
        if diff > max_time_diff_ms:
            warnings += 1

        # Chinese main line, English second line
        merged.append(f"{z_idx}\n{z_time}\n{z_text}\n{e_text}\n")

    if warnings > 0:
        print(f"WARNING: {warnings}/{min_len} entries have >{max_time_diff_ms}ms time diff",
              file=sys.stderr)

    # Handle remaining entries (if lengths differ)
    if len(zh_entries) > min_len:
        for z_idx, z_time, z_text in zh_entries[min_len:]:
            merged.append(f"{z_idx}\n{z_time}\n{z_text}\n\n")
        print(f"WARNING: {len(zh_entries) - min_len} extra Chinese entries appended without English",
              file=sys.stderr)
    elif len(en_entries) > min_len:
        for e_idx, e_time, e_text in en_entries[min_len:]:
            merged.append(f"{e_idx}\n{e_time}\n\n{e_text}\n")
        print(f"WARNING: {len(en_entries) - min_len} extra English entries appended without Chinese",
              file=sys.stderr)

    return merged


def main():
    if len(sys.argv) != 4:
        print("Usage: python merge_bilingual_srt.py <zh.srt> <en.srt> <output.srt>", file=sys.stderr)
        sys.exit(1)

    zh_path, en_path, out_path = sys.argv[1], sys.argv[2], sys.argv[3]

    zh = parse_srt(zh_path)
    en = parse_srt(en_path)

    print(f"Chinese SRT: {len(zh)} entries")
    print(f"English SRT: {len(en)} entries")

    result = merge_bilingual(zh, en)

    with open(out_path, 'w', encoding='utf-8') as f:
        f.write('\n'.join(result) + '\n')

    print(f"Bilingual SRT saved to {out_path} ({len(result)} entries)")


if __name__ == '__main__':
    main()
