#!/usr/bin/env python3

# Written by telenok-scripts/uniq/uniq_assets.py (OD-349) from telenok-scripts/uniq/uniq_assets_data/EncodeBundledKeys.py:
# edit it there, the codemod copies it here.

# Telenok: the en.lproj/Localizable.strings the app bundles carries its keys under Telenok's own names.
#
# Every key with a dot (the app's own lookups, `strings.Chat_Title` → "Chat.Title") is written as
# "~" + its cipher (telenok-scripts/uniq/uniq_names.py: UTF-8 XOR a SplitMix64 keystream seeded by salt.txt, base32
# lowercase), so the key cannot be read back without the seed; the texts and their order are untouched. The source file keeps the plain keys, so the
# Swift names GenerateStrings.py makes from it do not change. Readers drop the marker when they load the
# bundled file: TlkStringTable's components and English fallback (Telegram/TlkStrings, TlkUtils.tlkDecodeBundledKeys)
# and LanguageSuggestionController.swift. Server language packs keep sending the plain keys,
# which is what every lookup uses once the file is loaded.
#
# Keys without a dot (PUSH_MESSAGE_TEXT and the other push keys, ForwardedPhotos_1, …) stay as they are:
# iOS itself resolves an APNs alert's loc-key in the main bundle's Localizable.strings when the
# notification service extension does not rewrite it.

import argparse
import re
import sys

MARKER = '~'
SEED = 0xBB6C85CC807B9B16  # uniq_assets.py writes seed64(salt.txt) here in the copy
MASK = (1 << 64) - 1
ALPHABET = 'abcdefghijklmnopqrstuvwxyz234567'


def _keystream(n):
    state = (SEED ^ ((n * 0x9E3779B97F4A7C15) & MASK)) & MASK
    out = bytearray()
    while len(out) < n:
        state = (state + 0x9E3779B97F4A7C15) & MASK
        z = state
        z = ((z ^ (z >> 30)) * 0xBF58476D1CE4E5B9) & MASK
        z = ((z ^ (z >> 27)) * 0x94D049BB133111EB) & MASK
        z ^= z >> 31
        out += z.to_bytes(8, 'little')
    return bytes(out[:n])


def cipher(text: str) -> str:
    data = text.encode('utf-8')
    acc, bits, out = 0, 0, []
    for b in bytes(a ^ k for a, k in zip(data, _keystream(len(data)))):
        acc = (acc << 8) | b
        bits += 8
        while bits >= 5:
            bits -= 5
            out.append(ALPHABET[(acc >> bits) & 31])
    if bits:
        out.append(ALPHABET[(acc << (5 - bits)) & 31])
    return ''.join(out)


def decipher(code: str) -> str:
    acc, bits, data = 0, 0, bytearray()
    for ch in code:
        acc = (acc << 5) | ALPHABET.index(ch)
        bits += 5
        if bits >= 8:
            bits -= 8
            data.append((acc >> bits) & 0xFF)
    return bytes(a ^ k for a, k in zip(data, _keystream(len(data)))).decode('utf-8')
KEY_LINE = re.compile(r'^"((?:[^"\\]|\\.)*)"(\s*=)', re.M)
ANY_KEY = re.compile(r'^\s*"((?:[^"\\]|\\.)*)"\s*=', re.M)


def encode_key(key: str) -> str:
    # A key with an escape (\") is left plain: the cipher must see the key the app looks up, not its spelling.
    return MARKER + cipher(key) if '.' in key and '\\' not in key else key


def decode_key(key: str) -> str:
    return decipher(key[len(MARKER):]) if key.startswith(MARKER) else key


def encode(text: str) -> str:
    return KEY_LINE.sub(lambda m: '"' + encode_key(m.group(1)) + '"' + m.group(2), text)


def main():
    parser = argparse.ArgumentParser(prog='EncodeBundledKeys')
    parser.add_argument('--source', required=True, help='Path to the source Localizable.strings')
    parser.add_argument('--out', required=True, help='Path to the bundled Localizable.strings')
    args = parser.parse_args()

    with open(args.source, encoding='utf-8') as f:
        text = f.read()
    if any(key.startswith(MARKER) for key in ANY_KEY.findall(text)):
        sys.exit('EncodeBundledKeys: the source already has a key starting with ' + MARKER)
    result = encode(text)

    # Every key line was rewritten, and nothing but the keys changed.
    source_keys = ANY_KEY.findall(text)
    result_keys = ANY_KEY.findall(result)
    if len(source_keys) != len(KEY_LINE.findall(text)):
        sys.exit('EncodeBundledKeys: a key does not start its line')
    if [decode_key(key) for key in result_keys] != source_keys:
        sys.exit('EncodeBundledKeys: the encoded keys do not decode to the source keys')
    if ANY_KEY.sub('', result) != ANY_KEY.sub('', text):
        sys.exit('EncodeBundledKeys: a text changed')

    with open(args.out, 'w', encoding='utf-8') as f:
        f.write(result)


if __name__ == '__main__':
    main()
