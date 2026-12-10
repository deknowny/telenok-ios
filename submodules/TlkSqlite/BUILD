load("@build_bazel_rules_swift//swift:swift.bzl", "swift_library")
load("@rules_cc//cc:objc_library.bzl", "objc_library")

# C shim exposing the *system* SQLite (libsqlite3 from the SDK) to Swift.
# This replaces the vendored SQLCipher C fork (//submodules/sqlcipher): we no
# longer ship our own sqlite3.c, we link Apple's libsqlite3 and do page
# encryption ourselves in Swift (OD-364 part C).
objc_library(
    name = "CTlkSqlite",
    enable_modules = True,
    module_name = "CTlkSqlite",
    hdrs = ["Sources/CTlkSqlite/include/shim.h"],
    includes = [
        "Sources/CTlkSqlite/include",
    ],
    sdk_dylibs = [
        "sqlite3",
    ],
    sdk_frameworks = [
        "Foundation",
    ],
    visibility = [
        "//visibility:public",
    ],
)

# The page-encrypting SQLite VFS (AES-GCM via CryptoKit) and key-provider
# abstraction. Postbox feeds the key via its own Kovuze parameters, so this
# target does not depend on part B's module (Rinozob). The optional bridge in
# RinozobBridge.swift (#if canImport(Rinozob)) stays dormant until a build adds
# "//submodules/BuildConfig:BuildConfig" to deps here.
swift_library(
    name = "TlkSqliteVFS",
    module_name = "TlkSqliteVFS",
    srcs = glob([
        "Sources/TlkSqliteVFS/*.swift",
    ]),
    deps = [
        ":CTlkSqlite",
    ],
    visibility = [
        "//visibility:public",
    ],
)
