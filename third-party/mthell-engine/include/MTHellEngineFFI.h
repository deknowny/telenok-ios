// The module's only header: mthell_engine.h with the ABI's plain names (mt_engine_create, ...),
// each bound by an asm label to mthell's prefixed symbol (_mthell_mt_engine_create, ...). The Swift
// wrapper (submodules/MTProtoRustEngine, built as MTHellEngine) calls mthell, the app's only engine
// (OD-342).
#define MTHELL_ENGINE_HOST_NAMES 1
#include "mthell_engine.h"
