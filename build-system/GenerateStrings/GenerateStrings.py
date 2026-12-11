#!/bin/pyton3

# Based on https://github.com/chrisballinger/python-localizable

import argparse
import sys
import re
import codecs
import struct

from typing import Dict, List


def _unescape_key(s):
    return s.replace('\\\n', '')


def _unescape(s):
    s = s.replace('\\\n', '')
    return s.replace('\\"', '"').replace(r'\n', '\n').replace(r'\r', '\r')


def _get_content(filename: str):
    if filename is None:
        return None
    return _get_content_from_file(filename, 'utf-8')


def _get_content_from_file(filename: str, encoding: str):
    f = open(filename, 'rb')
    try:
        f = codecs.open(filename, 'r', encoding=encoding)
        return f.read()
    except IOError as e:
        print("Error opening file %s with encoding %s: %s" % (filename, encoding, e.message))
    except Exception as e:
        print("Unhandled exception: %s" % e)
    finally:
        f.close()


def parse_strings(filename: str):
    content = _get_content(filename=filename)

    stringset = []
    f = content
    if f.startswith(u'\ufeff'):
        f = f.lstrip(u'\ufeff')
    # regex for finding all comments in a file
    cp = r'(?:/\*(?P<comment>(?:[^*]|(?:\*+[^*/]))*\**)\*/)'
    p = re.compile(r'(?:%s[ \t]*[\n]|[\r\n]|[\r])?(?P<line>(("(?P<key>[^"\\]*(?:\\.[^"\\]*)*)")|('
                   r'?P<property>\w+))\s*=\s*"(?P<value>[^"\\]*(?:\\.[^"\\]*)*)"\s*;)' % cp, re.DOTALL | re.U)
    c = re.compile(r'//[^\n]*\n|/\*(?:.|[\r\n])*?\*/', re.U)
    ws = re.compile(r'\s+', re.U)
    end = 0
    for i in p.finditer(f):
        start = i.start('line')
        end_ = i.end()
        key = i.group('key')
        if not key:
            key = i.group('property')
        value = i.group('value')
        while end < start:
            m = c.match(f, end, start) or ws.match(f, end, start)
            if not m or m.start() != end:
                print("Invalid syntax: %s" % f[end:start])
            end = m.end()
        end = end_
        key = _unescape_key(key)
        stringset.append({'key': key, 'value': _unescape(value)})
    return stringset


class PositionalArgument:
    def __init__(self, index: int, kind: str):
        self.index = index
        self.kind = kind


class Entry:
    def __init__(self, name: str, is_pluralized: bool, positional_arguments: [PositionalArgument]):
        self.name = name
        self.is_pluralized = is_pluralized
        self.positional_arguments = positional_arguments


def parse_positional_arguments(string: str) -> [PositionalArgument]:
    result = list()

    implicit_index = 0
    argument = re.compile(r'%((\d+)\$)?([@d])', re.U)
    start_position = 0
    while True:
        m = argument.search(string, start_position)
        if m is None:
            break
        index = m.group(2)
        if index is None:
            index = implicit_index
            implicit_index += 1
        else:
            index = int(index)
        kind = m.group(3)
        result.append(PositionalArgument(index=index, kind=kind))
        start_position = m.end(0)

    return result


def parse_entries(strings: [dict]) -> [Entry]:
    entries: List[Entry] = []
    pluralized = re.compile(r'^(.*?)_(0|1|2|3_10|many|any)$', re.U)
    processed_entries = set()
    for string in strings:
        key = string['key']
        m = pluralized.match(key)
        if m is not None:
            raw_key = m.group(1)

            positional_arguments = parse_positional_arguments(string['value'])

            if raw_key in processed_entries:
                for i in range(0, len(entries)):
                    if entries[i].name == raw_key:
                        if len(entries[i].positional_arguments) < len(positional_arguments):
                            entries[i].positional_arguments = positional_arguments
                continue
            processed_entries.add(raw_key)

            entries.append(Entry(
                name=raw_key,
                is_pluralized=True,
                positional_arguments=positional_arguments
            ))
        else:
            if key in processed_entries:
                continue
            processed_entries.add(key)

            entries.append(Entry(
                name=key,
                is_pluralized=False,
                positional_arguments=parse_positional_arguments(string['value'])
            ))

    had_error = False
    for entry in entries:
        if entry.is_pluralized:
            if len(entry.positional_arguments) > 1:
                print('Pluralized key "{}" needs to contain at most 1 positional argument, {} were provided'
                      .format(entry.name, len(entry.positional_arguments)))
                had_error = True

    if had_error:
        sys.exit(1)

    entries.sort(key=lambda x: x.name)
    return entries


def write_string(file, string: str):
    file.write((string + '\n').encode('utf-8'))


def write_bin_uint32(file, value: int):
    file.write(struct.pack('I', value))


def write_bin_uint8(file, value: int):
    file.write(struct.pack('B', value))


def write_bin_string(file, value: str):
    file.write(value.encode('utf-8'))


def sanitize_entry_identifer(string: str) -> str:
    return string.replace('.', '_')


SWIFT_KEYWORDS = {
    'associatedtype', 'class', 'deinit', 'enum', 'extension', 'fileprivate', 'func', 'import', 'init', 'inout',
    'internal', 'let', 'open', 'operator', 'private', 'protocol', 'public', 'rethrows', 'static', 'struct',
    'subscript', 'typealias', 'var', 'break', 'case', 'continue', 'default', 'defer', 'do', 'else', 'fallthrough',
    'for', 'guard', 'if', 'in', 'repeat', 'return', 'switch', 'where', 'while', 'as', 'Any', 'catch', 'false', 'is',
    'nil', 'super', 'self', 'Self', 'throw', 'throws', 'true', 'try', 'Type', 'Protocol',
}

# Members TlkStringTable has itself (Telegram/TlkStrings/TlkStringTable.swift); a key must not take their names.
RESERVED_MEMBERS = {
    'lc', 'primaryComponent', 'secondaryComponent', 'baseLanguageCode', 'groupingSeparator', 'tlkSingle',
    'tlkFormatted', 'tlkPluralized', 'hash', 'key',
}


def swift_member_name(entry: Entry) -> str:
    name = sanitize_entry_identifer(entry.name)
    if not re.match(r'^[A-Za-z_][A-Za-z0-9_]*$', name) or name in SWIFT_KEYWORDS or name in RESERVED_MEMBERS:
        raise Exception('Key "{}" does not make a Swift member name'.format(entry.name))
    return name


# Telenok (objc-audit stage 2): the accessors are Swift, an extension of TlkStringTable (module TlkStrings; its
# runtime is Telegram/TlkStrings/TlkStringTable.swift). Each accessor asks by the key's id; the ids map to keys in
# PresentationStrings.data, so the keys are not string literals of the binary. Was an Objective-C
# PresentationStrings.h/.m (_PresentationStrings & co.), old: build-system/GenerateStrings/GenerateStrings.py@telenok-main.
def generate(swift_path: str, data_path: str, entries: [Entry]):
    print('Generating strings into:\n{}\n{}'.format(swift_path, data_path))
    seen = set()
    with open(swift_path, 'wb') as swift_file, open(data_path, 'wb') as data_file:
        write_string(swift_file, '''// Automatically-generated file (build-system/GenerateStrings/GenerateStrings.py), do not edit

public extension TlkStringTable {''')
        entry_keys = []
        for entry in entries:
            name = swift_member_name(entry)
            if name in seen:
                raise Exception('Two keys make the Swift member {}'.format(name))
            seen.add(name)

            entry_key_id = len(entry_keys)
            entry_keys.append(entry.name)

            if entry.is_pluralized:
                write_string(swift_file, '    func `{name}`(_ value: Int32) -> String {{ return self.tlkPluralized({key_id}, value) }}'.format(
                    name=name, key_id=entry_key_id))
            elif len(entry.positional_arguments) != 0:
                parameters = []
                arguments = []
                for argument_index, argument in enumerate(entry.positional_arguments):
                    if argument.kind == 'd':
                        parameters.append('_ _{}: Int'.format(argument_index))
                        arguments.append('String(_{})'.format(argument_index))
                    elif argument.kind == '@':
                        parameters.append('_ _{}: String'.format(argument_index))
                        arguments.append('_{}'.format(argument_index))
                    else:
                        raise Exception('Unsupported argument type {}'.format(argument.kind))
                write_string(swift_file, '    func `{name}`({parameters}) -> TlkFormattedText {{ return self.tlkFormatted({key_id}, [{arguments}]) }}'.format(
                    name=name, parameters=', '.join(parameters), key_id=entry_key_id, arguments=', '.join(arguments)))
            else:
                write_string(swift_file, '    var `{name}`: String {{ return self.tlkSingle({key_id}) }}'.format(
                    name=name, key_id=entry_key_id))
        write_string(swift_file, '}')

        write_bin_uint32(data_file, len(entry_keys))
        for entry_key in entry_keys:
            write_bin_uint8(data_file, len(entry_key.encode('utf-8')))
            write_bin_string(data_file, entry_key)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(prog='GenerateStrings')

    parser.add_argument(
        '--source',
        required=True,
        help='Path to Localizable.strings',
        metavar='path'
    )
    parser.add_argument(
        '--outSwift',
        required=True,
        help='Path to the generated TlkStringAccessors.swift',
        metavar='path'
    )
    parser.add_argument(
        '--outData',
        required=True,
        help='Path to PresentationStrings.data',
        metavar='path'
    )

    if len(sys.argv) < 2:
        parser.print_help()
        sys.exit(1)

    args = parser.parse_args()

    parsed_strings = parse_strings(args.source)
    all_entries = parse_entries(parsed_strings)
    generate(swift_path=args.outSwift, data_path=args.outData, entries=all_entries)
