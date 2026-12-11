#ifndef TLK_SQLITE_SHIM_H
#define TLK_SQLITE_SHIM_H

/*
 * TlkSqlite C shim.
 *
 * We build against the *system* SQLite shipped in the Apple SDK (libsqlite3),
 * not a vendored SQLCipher C fork. This header just re-exports the SDK's
 * <sqlite3.h> so Swift can see sqlite3_vfs / sqlite3_io_methods and the C API.
 */

#include <sqlite3.h>

#endif /* TLK_SQLITE_SHIM_H */
