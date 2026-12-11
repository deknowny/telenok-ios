"""Host test for SourcePathMap.py (OD-360, binary-strings axis): the release build must map the source path of
every tree module out of the binary, the Telegram* modules included.

`#file`, `__FILE__` and Rust panic locations put source paths into the binary. SourcePathMap.release_arguments
feeds swiftc `-file-prefix-map`, clang `-ffile-prefix-map` and rustc `--remap-path-prefix` for every folder under
submodules/ and third-party/, plus Telegram/. This test locks in that the big Telegram* modules
(TelegramUI, TelegramCore, TelegramCallsUI, TelegramPresentationData, and Telegram/ itself) are covered and that
all three compiler families get a remap for them, so a future refactor cannot quietly drop them.

Note (not a regression this test guards): swiftc's `-file-prefix-map` remaps debug/coverage/index paths, not the
`#file` literal itself (checked with 6.4.2); shrinking `#file` needs ConciseMagicFile, tracked separately. The
prebuilt mthell engine (garvis crates/telegram/mthell-engine-ffi) is remapped in its own build, not here.

    python3 -I build-system/Make/tests/test_source_path_map.py
"""

import os
import sys
import unittest

MAKE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
REPO_ROOT = os.path.dirname(os.path.dirname(MAKE_DIR))
if MAKE_DIR not in sys.path:
    sys.path.insert(0, MAKE_DIR)

import SourcePathMap

# The modules the OD-360 brief calls out, plus the root folder. Each must get a prefix mapping.
REQUIRED = [
    "Telegram/",
    "submodules/TelegramCore/",
    "submodules/TelegramUI/",
    "submodules/TelegramCallsUI/",
    "submodules/TelegramPresentationData/",
    "submodules/Display/",
]


class SourcePathMapCoverage(unittest.TestCase):
    def setUp(self):
        self.prefixes = dict(SourcePathMap.prefixes(REPO_ROOT))
        self.args = SourcePathMap.release_arguments(REPO_ROOT)

    def test_salt_present(self):
        # Without the uniq salt there are no mappings at all; the release build must not silently ship raw paths.
        self.assertTrue(self.prefixes, "SourcePathMap produced no prefixes (uniq salt missing? run forks-init)")

    def test_required_modules_covered(self):
        for prefix in REQUIRED:
            self.assertIn(prefix, self.prefixes, "SourcePathMap does not map {}".format(prefix))

    def test_every_telegram_submodule_covered(self):
        base = os.path.join(REPO_ROOT, "submodules")
        telegram_dirs = ["submodules/{}/".format(d) for d in os.listdir(base)
                         if d.startswith("Telegram") and os.path.isdir(os.path.join(base, d))]
        self.assertTrue(telegram_dirs)
        for prefix in telegram_dirs:
            self.assertIn(prefix, self.prefixes, "SourcePathMap does not map {}".format(prefix))

    def test_all_three_compiler_families_remapped(self):
        # For a representative Telegram* module, swiftc, clang and rustc must each receive a remap to the same word.
        prefix = "submodules/TelegramUI/"
        replacement = self.prefixes[prefix]
        joined = "\n".join(self.args)
        self.assertIn("-file-prefix-map", joined, "no swiftc -file-prefix-map emitted")
        self.assertIn("--copt=-ffile-prefix-map={}={}".format(prefix, replacement), self.args,
                      "no clang -ffile-prefix-map for TelegramUI")
        self.assertIn("--@build_bazel_rules_swift//swift:copt={}={}".format(prefix, replacement), self.args,
                      "no swiftc file-prefix-map value for TelegramUI")
        self.assertIn("--@rules_rust//rust/settings:extra_rustc_flag=--remap-path-prefix={}={}".format(prefix, replacement),
                      self.args, "no rustc --remap-path-prefix for TelegramUI")


if __name__ == "__main__":
    unittest.main(verbosity=2)
