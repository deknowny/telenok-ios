"""Telenok (OD-349, uniq pass 2): release builds keep no source paths of the tree in the binary.

`#file` (fatalError, precondition, loggers), `__FILE__` and Rust panic locations put paths such as
`submodules/TelegramUI/Sources/ChatController.swift` into the release binary (563 in TlkUI of 1.0.100041).
- Swift: the upcoming feature ConciseMagicFile makes `#file` "Module/File.swift" (module names are the uniq ones).
  Swift's `-file-prefix-map` remaps debug/coverage/index info only, not `#file` (checked with swiftc 6.4.2).
  `#filePath` keeps the full path; only tests use it (fixtures next to the test file).
- clang `-ffile-prefix-map` and rustc `--remap-path-prefix`: every source folder below `submodules/` and
  `third-party/`, and `Telegram/` itself, is mapped to an opaque word from telenok-scripts/uniq/salt.txt
  (uniq_names.opaque, kind "path"). The prefixes do not overlap (one per top folder), so their order does not matter.
Release only: debug builds keep real paths for the debugger and for tests that find fixtures by `#file`.
Deterministic: the same tree and salt give the same arguments.
"""

import os
import sys

TOPS = ("submodules", "third-party")
ROOT_DIRS = ("Telegram",)


def _uniq_names(repo_root):
    path = os.path.join(repo_root, "telenok-scripts", "uniq")
    if not os.path.isfile(os.path.join(path, "salt.txt")):
        return None
    if path not in sys.path:
        sys.path.insert(0, path)
    import uniq_names
    return uniq_names


def prefixes(repo_root):
    """[(prefix, replacement)] for the source folders of the tree."""
    names = _uniq_names(repo_root)
    if names is None:
        return []
    salt = names.salt()
    folders = [d for d in ROOT_DIRS if os.path.isdir(os.path.join(repo_root, d))]
    for top in TOPS:
        base = os.path.join(repo_root, top)
        if os.path.isdir(base):
            folders += [top + "/" + d for d in sorted(os.listdir(base))
                        if not d.startswith(".") and os.path.isdir(os.path.join(base, d))]
    taken = set()
    out = []
    for folder in folders:
        word = names.opaque("path", folder, taken, salt)
        taken.add(word)
        out.append((folder + "/", word.lower() + "/"))
    return out


def release_arguments(repo_root):
    args = []
    for prefix, replacement in prefixes(repo_root):
        args += [
            "--copt=-ffile-prefix-map={}={}".format(prefix, replacement),
            "--@build_bazel_rules_swift//swift:copt=-file-prefix-map",
            "--@build_bazel_rules_swift//swift:copt={}={}".format(prefix, replacement),
            "--@rules_rust//rust/settings:extra_rustc_flag=--remap-path-prefix={}={}".format(prefix, replacement),
        ]
    return args
