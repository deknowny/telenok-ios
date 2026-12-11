/* mthell's MTProto engine: the C ABI of the swappable MTProto engine, ABI version 5.
 *
 * Built with the cargo feature `prefixed-symbols`, the library exports every entry point as
 * `mthell_mt_*` (`mthell_mt_engine_create`, ...), so it links into one binary beside another engine
 * that exports the same ABI under the plain `mt_*` names. Without the feature it exports the plain
 * names and is a drop-in `libmtproto_engine_ffi.a`.
 *
 * Names in C:
 * - by default this header declares the prefixed names (`mthell_mt_engine_create(...)`);
 * - with MTHELL_ENGINE_HOST_NAMES defined it declares the plain names (`mt_engine_create(...)`),
 *   each bound to its prefixed symbol with an asm label. A host written against the plain names
 *   (for example a Swift wrapper that imports them) then calls mthell without a source change.
 *   Never let one translation unit (or Swift module) see this header in that mode together with
 *   another engine's header: both would declare `mt_engine_create`, bound to different symbols.
 *
 * Versions: MTHELL_ENGINE_ABI_VERSION is the swappable engine's ABI, which its hosts check for an
 * exact match; additions that only mthell has (the connectivity config, route memory, the local
 * MTProxy router) never change it. 6 (OD-355): MTStreamTarget.carrier 2 (a phone nearby) and the
 * relay's calls (mt_engine_set_nearby, mt_relay_*), which a host must serve. The router's calls and structs carry their own version,
 * MTHELL_ROUTER_ABI_VERSION (mt_router_abi_version()): a new call or event raises neither, a
 * changed struct or meaning raises the router's.
 *
 * Types and constants are the same in both modes and keep the ABI's names and layouts (every struct
 * matches `#[repr(C)]` in src/abi.rs field for field). The behaviour of each call is documented on
 * its Rust function in src/lib.rs.
 */
#ifndef MTHELL_ENGINE_H
#define MTHELL_ENGINE_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* What mt_engine_abi_version() returns. */
#define MTHELL_ENGINE_ABI_VERSION 6
/* What mt_router_abi_version() returns. */
#define MTHELL_ROUTER_ABI_VERSION 2

#if defined(MTHELL_ENGINE_HOST_NAMES)
#  if defined(__APPLE__)
#    define MTHELL_ENGINE_SYMBOL(name) __asm__("_mthell_" #name)
#  else
#    define MTHELL_ENGINE_SYMBOL(name) __asm__("mthell_" #name)
#  endif
#  define MTHELL_ENGINE_NAME(name) name
#else
#  define MTHELL_ENGINE_SYMBOL(name)
#  define MTHELL_ENGINE_NAME(name) mthell_##name
#endif

/* Handles. */
typedef struct MTEngine MTEngine;
typedef struct MTBuffer MTBuffer;
typedef uint64_t MTSessionHandle;
typedef uint64_t MTRequestId;

/* Memory the host lends for the duration of a call. */
typedef struct {
    const uint8_t *data;
    size_t length;
} MTBytes;

/* UTF-8, not NUL-terminated. */
typedef struct {
    const char *data;
    size_t length;
} MTString;

typedef struct {
    int64_t salt;
    double valid_since;
    double valid_until;
} MTSaltEntry;

typedef struct {
    MTString host;
    uint16_t port;
    MTBytes secret;
} MTAddress;

typedef struct {
    MTBytes key;
    int32_t expires_at;
    int64_t bound_to;
    const MTSaltEntry *salts;
    size_t salt_count;
    uint8_t has_init_hash;
    MTString init_hash;
} MTTemporaryKey;

/* MTProxy.kind */
enum {
    MTProxyKindNone = 0,
    MTProxyKindSocks5 = 1,
    MTProxyKindMTProxy = 2,
    MTProxyKindHttp = 3,
    MTProxyKindWeb = 4,
};

typedef struct {
    uint8_t kind;
    MTString host;
    uint16_t port;
    MTString username;
    MTString password;
    MTBytes secret;
} MTProxy;

typedef struct {
    int32_t layer;
    int32_t api_id;
    MTString device_model;
    MTString system_version;
    MTString app_version;
    MTString system_lang_code;
    MTString lang_pack;
    MTString lang_code;
    uint8_t has_proxy;
    MTString proxy_address;
    int32_t proxy_port;
    uint8_t has_params;
    MTBytes params;
    MTString init_hash;
    uint8_t disable_updates;
} MTEnvironment;

/* MTSessionSetup.role */
enum {
    MTSessionRoleMain = 0,
    MTSessionRoleWorker = 1,
    MTSessionRoleWorkerRequiringAuthToken = 2,
    MTSessionRoleCdn = 3,
};

/* MTSessionSetup.framing */
enum {
    MTFramingAbridged = 0,
    MTFramingIntermediate = 1,
    MTFramingPaddedIntermediate = 2,
};

typedef struct {
    int32_t datacenter_id;
    int16_t obfuscation_dc_id;
    uint8_t role;
    uint8_t framing;
    const MTAddress *addresses;
    size_t address_count;
    MTProxy proxy;
    MTBytes auth_key;
    const MTSaltEntry *salts;
    size_t salt_count;
    uint8_t has_init_hash;
    MTString init_hash;
    uint8_t generate_key;
    const MTString *public_keys_pem;
    size_t public_key_count;
    int32_t temp_key_expires_in;
    const MTEnvironment *environment;
    double time_difference;
    uint8_t online;
    uint8_t paused;
    uint8_t keep_connected;
    double idle_disconnect_after;
    double request_timeout;
    int32_t pfs_lifetime;
    uint8_t pfs_make_permanent_key;
    const MTTemporaryKey *pfs_temporary_key;
} MTSessionSetup;

/* MTRequest.flags */
enum {
    MTRequestFlagAutomaticFloodWait = 1 << 0,
    MTRequestFlagReportFloodWait = 1 << 1,
    MTRequestFlagRetryServerErrors = 1 << 2,
    MTRequestFlagQuickAck = 1 << 3,
    MTRequestFlagProgress = 1 << 4,
    MTRequestFlagTimeoutTimer = 1 << 5,
    MTRequestFlagWithoutUpdates = 1 << 6,
    MTRequestFlagDelegateRetryDecisions = 1 << 7,
};

typedef struct {
    MTRequestId id;
    MTBytes body;
    uint32_t flags;
    uint32_t expected_response_size;
    MTRequestId invoke_after;
} MTRequest;

/* src/abi.rs `kind`. */
typedef enum {
    MTEventKindCompleted = 1,
    MTEventKindFailed = 2,
    MTEventKindAcknowledged = 3,
    MTEventKindProgress = 4,
    MTEventKindFloodWaitReported = 5,
    MTEventKindAuthorizationRequired = 6,
    MTEventKindSoftAuthReset = 7,
    MTEventKindAuthTokenRequired = 8,
    MTEventKindTemporaryKeyRejected = 9,
    MTEventKindInitHashStored = 10,
    MTEventKindInitHashCleared = 11,
    MTEventKindVerificationRequired = 12,
    MTEventKindUpdatesReset = 13,
    MTEventKindUpdate = 14,
    MTEventKindTimeDifferenceUpdated = 15,
    MTEventKindSaltsUpdated = 16,
    MTEventKindPong = 17,
    MTEventKindConnectionState = 18,
    MTEventKindAuthKeyRequired = 19,
    MTEventKindAuthKeyInvalid = 20,
    MTEventKindAuthKeyCreated = 21,
    MTEventKindAuthKeyCreationFailed = 22,
    MTEventKindTransportFlood = 23,
    MTEventKindNetworkUsage = 24,
    MTEventKindAddressResult = 25,
    MTEventKindClosed = 26,
    MTEventKindRetryDecisionRequired = 27,
    MTEventKindAuthKeyDestroyed = 28,
    MTEventKindConnectionDropped = 29,
    MTEventKindTemporaryKeyBound = 30,
    MTEventKindTemporaryKeyBindFailed = 31,
    MTEventKindPermanentKeyInvalid = 32,
    MTEventKindTemporaryKeyInUse = 33,
    MTEventKindTemporaryKeyDropped = 34,
    MTEventKindRouteMemoryChanged = 35,
    MTEventKindReleased = 36,
    /* Session 0: a newer signed connectivity config (payload: its bytes, integer1: its version)
     * for the host to keep and give back with mt_engine_set_connectivity_config next launch. */
    MTEventKindConnectivityConfig = 37,
    /* Session 0: the local MTProxy router carries its connections over another route (code:
     * MTRouterRoute*, text: the route's id, integer1: the DC id of the connection that confirmed it). */
    MTEventKindRouterRoute = 38,
    /* Session 0: the router turned a connection away or lost it (code: MTRouterError*, text: what
     * happened, integer1: the DC id when known). */
    MTEventKindRouterError = 39,
    /* Session 0: aggregate connection counters since the last such event, at most every 10 min
     * (payload: UTF-8 JSON `{"v":1,"from":<unix s>,"to":<unix s>,"rows":[{"hello":"apple",
     * "route":"public","attempts":N,"ok":N,"failed":N,"hello_failed":N,"dropped":N,"frozen":N}]}`;
     * integer1: the rows). Per FakeTLS hello profile (`none` without FakeTLS, `system` for the
     * host's TLS) and route kind (direct, public, gateway, web, tg_web, user). No address, proxy,
     * route id or network key. */
    MTEventKindHelloStats = 40,
    /* Session 0 (ABI 6): the relay's day ledger changed (payload: its bytes; hand them back in
     * MTRelayConfig.ledger at the next start). */
    MTEventKindRelayLedger = 41,
    /* Session 0 (ABI 6): what this device may send through phones nearby is used up (code:
     * MTRelayDeny*, text: its name, integer1: the allowance left in bytes). */
    MTEventKindRelayLimit = 42,
} MTEventKind;

/* MTEvent.flags of MTEventKindAuthKeyCreated */
enum {
    MTAuthKeyCreatedTemporary = 1 << 0,
    MTAuthKeyCreatedPermanent = 1 << 1,
};

/* MTEvent.flags of MTEventKindReleased */
enum {
    MTReleasedMayHaveRun = 1 << 0,
};

/* MTEvent.flags of MTEventKindConnectionState */
enum {
    MTConnectionStateNetworkAvailable = 1 << 0,
    MTConnectionStateConnected = 1 << 1,
    MTConnectionStateUpdatingConnectionContext = 1 << 2,
    MTConnectionStatePerformingServiceTasks = 1 << 3,
    MTConnectionStateProxyHasConnectionIssues = 1 << 4,
    MTConnectionStateAwaitingKeyBinding = 1 << 5,
};

/* MTEvent.flags of MTEventKindNetworkUsage */
enum {
    MTNetworkUsageCellular = 1 << 0,
};

/* MTEvent.code of MTEventKindVerificationRequired */
enum {
    MTVerificationKindApns = 1,
    MTVerificationKindRecaptcha = 2,
};

typedef struct {
    MTEventKind kind;
    MTRequestId request_id;
    int32_t code;
    uint32_t flags;
    MTString text;
    MTString text2;
    MTBuffer *payload;
    double value1;
    double value2;
    int64_t integer1;
    int64_t integer2;
    const MTSaltEntry *salts;
    size_t salt_count;
} MTEvent;

typedef void (*MTEventCallback)(void *context, MTSessionHandle session, const MTEvent *event);
typedef void (*MTLogCallback)(void *context, int32_t level, MTString message);

/* MTStreamTarget.carrier */
enum {
    /* The network: TCP (or TLS) to host:port. */
    MTStreamCarrierNone = 0,
    /* The host's WEB proxy carrier. */
    MTStreamCarrierWeb = 1,
    /* ABI 6: the air to a phone nearby; host is its node id in 16 hex digits, port 0. */
    MTStreamCarrierNearby = 2,
};

typedef struct {
    MTString host;
    uint16_t port;
    uint8_t tls;
    MTString server_name;
    MTString alpn;
    uint8_t carrier;
} MTStreamTarget;

typedef struct {
    void (*open)(void *context, uint64_t stream, const MTStreamTarget *target);
    void (*write)(void *context, uint64_t stream, MTBytes bytes);
    void (*close)(void *context, uint64_t stream);
    void (*resume)(void *context, uint64_t stream);
} MTStreamHost;

/* mt_session_set_transport's transport */
enum {
    MTTransportTcp = 0,
    MTTransportHttp = 1,
    MTTransportAuto = 2,
};

typedef struct {
    MTString host;
    uint16_t port;
    MTString path;
    MTString address;
    MTString ws_path;
} MTWebEndpoint;

/* The local MTProxy router (mt_router_*): an MTProxy on 127.0.0.1 for hosts that keep their own
 * MTProto (Android's tgnet, tdesktop). It accepts obfuscated2 with its secret (abridged,
 * intermediate or padded intermediate; no FakeTLS), reads the DC id from the header and carries the
 * frames over the engine's routes. docs/telenok/local-mtproxy.md in the garvis repository. */

/* MTRouterConfig.flags */
enum {
    /* Telegram's addresses only: no public proxy, no gateway. */
    MTRouterFlagDirectOnly = 1 << 0,
};

/* MTRouterStatus.route, code of MTEventKindRouterRoute */
enum {
    MTRouterRouteNone = 0,
    MTRouterRouteDirect = 1,
    MTRouterRoutePublic = 2,
    MTRouterRouteGateway = 3,
    /* Router ABI 2: through a phone nearby. */
    MTRouterRouteNearby = 4,
};

/* code of MTEventKindRouterError */
enum {
    MTRouterErrorBadSecret = 1,
    MTRouterErrorUnknownDc = 2,
    MTRouterErrorNoRoute = 3,
    MTRouterErrorUpstream = 4,
    MTRouterErrorClient = 5,
    MTRouterErrorListener = 6,
};

/* dc_id as the client writes it into the obfuscated2 header: 1-5, +10000 for the test servers,
 * negative for media (falls back to the DC's own entry), CDN ids as Telegram numbers them. */
typedef struct {
    int32_t dc_id;
    MTAddress address;
} MTRouterDcAddress;

typedef struct {
    /* 0: a free port the system picks. */
    uint16_t port;
    uint32_t flags;
    /* 16 bytes (or 17 with a 0xdd prefix); empty: a random one. */
    MTBytes secret;
    /* A signed connectivity config (as mt_engine_set_connectivity_config); empty: the one in use. */
    MTBytes connectivity_config;
    /* Replaces the built-in DC table when not empty. */
    const MTRouterDcAddress *dc_addresses;
    size_t dc_address_count;
} MTRouterConfig;

/* The proxy to configure in the host: server 127.0.0.1, this port, this secret (hex). */
typedef struct {
    uint16_t port;
    uint8_t secret[16];
} MTRouterEndpoint;

typedef struct {
    uint8_t running;
    uint8_t route;
    uint16_t port;
    uint32_t connections;
    uint64_t accepted;
    uint64_t rejected;
    uint64_t failed;
    uint64_t bytes_received;
    uint64_t bytes_sent;
} MTRouterStatus;

/* Messages without internet through phones nearby (ABI 6, OD-355; src/relay_abi.rs). The host
 * finds the phones around (CoreBluetooth, Network.framework peer-to-peer), reports them with
 * mt_engine_set_nearby, opens streams over the air for MTStreamCarrierNearby targets and hands
 * streams neighbours opened to mt_relay_accept. One switch for both ways: mt_relay_configure. */

typedef struct {
    uint64_t node_id;
    /* Its distance to the internet: 0 its own network, 1 through a neighbour, ... 255 none. */
    uint8_t distance;
    /* 0-255, higher is better. */
    uint8_t quality;
} MTNearbyPeer;

/* A zero limit takes the engine's default (3 peers, 6 streams, 2 MB a minute, 30 MB a day,
 * 5 MB base credit). */
typedef struct {
    uint8_t enabled;
    /* This device's node id, kept by the host; 0: the engine picks one (MTRelayStatus.node_id). */
    uint64_t node_id;
    uint32_t max_peers;
    uint32_t max_streams;
    uint64_t bytes_per_minute;
    uint64_t bytes_per_day;
    uint64_t base_credit;
    /* The bytes of the last MTEventKindRelayLedger; empty: a new ledger. */
    MTBytes ledger;
} MTRelayConfig;

typedef struct {
    uint8_t enabled;
    /* To advertise: 0 own network, 255 none. */
    uint8_t distance;
    uint64_t node_id;
    uint32_t streams;
    uint32_t peers;
    /* Today (UTC): relayed for others, sent through others, what may still be sent. */
    uint64_t given;
    uint64_t taken;
    uint64_t allowance;
    uint64_t accepted;
    uint64_t denied;
} MTRelayStatus;

/* code of MTEventKindRelayLimit, the reasons a relay gives */
enum {
    MTRelayDenyVersion = 1,
    MTRelayDenyTtl = 2,
    MTRelayDenyLoop = 3,
    MTRelayDenyOff = 4,
    MTRelayDenyBusy = 5,
    MTRelayDenyLimit = 6,
    MTRelayDenyKeys = 7,
};

/* Engine. */
uint32_t MTHELL_ENGINE_NAME(mt_engine_abi_version)(void) MTHELL_ENGINE_SYMBOL(mt_engine_abi_version);
MTEngine *MTHELL_ENGINE_NAME(mt_engine_create)(uint32_t worker_threads, void *context, MTEventCallback on_event, MTLogCallback on_log) MTHELL_ENGINE_SYMBOL(mt_engine_create);
void MTHELL_ENGINE_NAME(mt_engine_destroy)(MTEngine *engine) MTHELL_ENGINE_SYMBOL(mt_engine_destroy);
MTRequestId MTHELL_ENGINE_NAME(mt_engine_next_request_id)(MTEngine *engine) MTHELL_ENGINE_SYMBOL(mt_engine_next_request_id);
void MTHELL_ENGINE_NAME(mt_engine_set_network_available)(MTEngine *engine, uint8_t available) MTHELL_ENGINE_SYMBOL(mt_engine_set_network_available);
void MTHELL_ENGINE_NAME(mt_engine_reset_connections)(MTEngine *engine) MTHELL_ENGINE_SYMBOL(mt_engine_reset_connections);
/* mthell: the network's opaque key; route memory is kept per key (empty: none kept). */
void MTHELL_ENGINE_NAME(mt_engine_set_network)(MTEngine *engine, MTBytes key) MTHELL_ENGINE_SYMBOL(mt_engine_set_network);
/* mthell: the bytes of the last MTEventKindRouteMemoryChanged (session 0) the host kept. */
void MTHELL_ENGINE_NAME(mt_engine_set_route_memory)(MTEngine *engine, MTBytes memory) MTHELL_ENGINE_SYMBOL(mt_engine_set_route_memory);
/* A signed connectivity config the host kept (mthell only; taken when it verifies and is newer). */
void MTHELL_ENGINE_NAME(mt_engine_set_connectivity_config)(MTEngine *engine, MTBytes config) MTHELL_ENGINE_SYMBOL(mt_engine_set_connectivity_config);

/* Streams the host carries. */
void MTHELL_ENGINE_NAME(mt_engine_set_stream_host)(MTEngine *engine, const MTStreamHost *host) MTHELL_ENGINE_SYMBOL(mt_engine_set_stream_host);
void MTHELL_ENGINE_NAME(mt_stream_opened)(MTEngine *engine, uint64_t stream) MTHELL_ENGINE_SYMBOL(mt_stream_opened);
uint8_t MTHELL_ENGINE_NAME(mt_stream_received)(MTEngine *engine, uint64_t stream, MTBytes bytes) MTHELL_ENGINE_SYMBOL(mt_stream_received);
void MTHELL_ENGINE_NAME(mt_stream_sent)(MTEngine *engine, uint64_t stream, size_t count) MTHELL_ENGINE_SYMBOL(mt_stream_sent);
void MTHELL_ENGINE_NAME(mt_stream_closed)(MTEngine *engine, uint64_t stream, MTString error) MTHELL_ENGINE_SYMBOL(mt_stream_closed);

/* Sessions. */
MTSessionHandle MTHELL_ENGINE_NAME(mt_session_create)(MTEngine *engine, const MTSessionSetup *setup) MTHELL_ENGINE_SYMBOL(mt_session_create);
void MTHELL_ENGINE_NAME(mt_session_destroy)(MTEngine *engine, MTSessionHandle session) MTHELL_ENGINE_SYMBOL(mt_session_destroy);
void MTHELL_ENGINE_NAME(mt_session_send)(MTEngine *engine, MTSessionHandle session, const MTRequest *request) MTHELL_ENGINE_SYMBOL(mt_session_send);
void MTHELL_ENGINE_NAME(mt_session_cancel)(MTEngine *engine, MTSessionHandle session, MTRequestId request) MTHELL_ENGINE_SYMBOL(mt_session_cancel);
void MTHELL_ENGINE_NAME(mt_session_set_paused)(MTEngine *engine, MTSessionHandle session, uint8_t paused) MTHELL_ENGINE_SYMBOL(mt_session_set_paused);
void MTHELL_ENGINE_NAME(mt_session_set_online)(MTEngine *engine, MTSessionHandle session, uint8_t online) MTHELL_ENGINE_SYMBOL(mt_session_set_online);
void MTHELL_ENGINE_NAME(mt_session_set_auth_key)(MTEngine *engine, MTSessionHandle session, MTBytes key, const MTSaltEntry *salts, size_t salt_count, uint8_t has_init_hash, MTString init_hash) MTHELL_ENGINE_SYMBOL(mt_session_set_auth_key);
void MTHELL_ENGINE_NAME(mt_session_set_addresses)(MTEngine *engine, MTSessionHandle session, const MTAddress *addresses, size_t count) MTHELL_ENGINE_SYMBOL(mt_session_set_addresses);
void MTHELL_ENGINE_NAME(mt_session_set_obfuscation_dc_id)(MTEngine *engine, MTSessionHandle session, int16_t dc_id) MTHELL_ENGINE_SYMBOL(mt_session_set_obfuscation_dc_id);
void MTHELL_ENGINE_NAME(mt_session_set_proxy)(MTEngine *engine, MTSessionHandle session, const MTProxy *proxy) MTHELL_ENGINE_SYMBOL(mt_session_set_proxy);
void MTHELL_ENGINE_NAME(mt_session_set_transport)(MTEngine *engine, MTSessionHandle session, uint8_t transport, uint16_t http_port) MTHELL_ENGINE_SYMBOL(mt_session_set_transport);
void MTHELL_ENGINE_NAME(mt_session_set_web_endpoint)(MTEngine *engine, MTSessionHandle session, const MTWebEndpoint *endpoint) MTHELL_ENGINE_SYMBOL(mt_session_set_web_endpoint);
void MTHELL_ENGINE_NAME(mt_session_use_telegram_web)(MTEngine *engine, MTSessionHandle session, uint8_t test) MTHELL_ENGINE_SYMBOL(mt_session_use_telegram_web);
uint8_t MTHELL_ENGINE_NAME(mt_session_enable_pfs)(MTEngine *engine, MTSessionHandle session, int32_t lifetime, const MTString *public_keys_pem, size_t public_key_count, uint8_t make_permanent_key, const MTTemporaryKey *temporary_key) MTHELL_ENGINE_SYMBOL(mt_session_enable_pfs);
void MTHELL_ENGINE_NAME(mt_session_offer_temporary_key)(MTEngine *engine, MTSessionHandle session, const MTTemporaryKey *key) MTHELL_ENGINE_SYMBOL(mt_session_offer_temporary_key);
void MTHELL_ENGINE_NAME(mt_session_allow_permanent_key)(MTEngine *engine, MTSessionHandle session, uint8_t allowed) MTHELL_ENGINE_SYMBOL(mt_session_allow_permanent_key);
void MTHELL_ENGINE_NAME(mt_session_update_environment)(MTEngine *engine, MTSessionHandle session, const MTEnvironment *environment, const MTRequest *noop) MTHELL_ENGINE_SYMBOL(mt_session_update_environment);
void MTHELL_ENGINE_NAME(mt_session_set_auth_token_ready)(MTEngine *engine, MTSessionHandle session, uint8_t ready) MTHELL_ENGINE_SYMBOL(mt_session_set_auth_token_ready);
void MTHELL_ENGINE_NAME(mt_session_resolve_apns)(MTEngine *engine, MTSessionHandle session, MTRequestId request, MTString nonce, MTString secret) MTHELL_ENGINE_SYMBOL(mt_session_resolve_apns);
void MTHELL_ENGINE_NAME(mt_session_resolve_recaptcha)(MTEngine *engine, MTSessionHandle session, MTRequestId request, MTString token) MTHELL_ENGINE_SYMBOL(mt_session_resolve_recaptcha);
void MTHELL_ENGINE_NAME(mt_session_fail_request)(MTEngine *engine, MTSessionHandle session, MTRequestId request, int32_t code, MTString message) MTHELL_ENGINE_SYMBOL(mt_session_fail_request);
void MTHELL_ENGINE_NAME(mt_session_decide_retry)(MTEngine *engine, MTSessionHandle session, MTRequestId request, uint8_t retry) MTHELL_ENGINE_SYMBOL(mt_session_decide_retry);
void MTHELL_ENGINE_NAME(mt_session_invalidate_initialization)(MTEngine *engine, MTSessionHandle session) MTHELL_ENGINE_SYMBOL(mt_session_invalidate_initialization);
void MTHELL_ENGINE_NAME(mt_session_set_time_difference)(MTEngine *engine, MTSessionHandle session, double difference) MTHELL_ENGINE_SYMBOL(mt_session_set_time_difference);
void MTHELL_ENGINE_NAME(mt_session_destroy_auth_key)(MTEngine *engine, MTSessionHandle session) MTHELL_ENGINE_SYMBOL(mt_session_destroy_auth_key);
void MTHELL_ENGINE_NAME(mt_session_drain)(MTEngine *engine, MTSessionHandle session, double deadline) MTHELL_ENGINE_SYMBOL(mt_session_drain);

/* The local MTProxy router. */
uint32_t MTHELL_ENGINE_NAME(mt_router_abi_version)(void) MTHELL_ENGINE_SYMBOL(mt_router_abi_version);
/* 1: listening, endpoint written; 0: the port could not be taken. Restarts a running router. */
uint8_t MTHELL_ENGINE_NAME(mt_router_start)(MTEngine *engine, const MTRouterConfig *config, MTRouterEndpoint *endpoint) MTHELL_ENGINE_SYMBOL(mt_router_start);
void MTHELL_ENGINE_NAME(mt_router_stop)(MTEngine *engine) MTHELL_ENGINE_SYMBOL(mt_router_stop);
/* 1 while a router runs (status written; zeroed otherwise). */
uint8_t MTHELL_ENGINE_NAME(mt_router_status)(MTEngine *engine, MTRouterStatus *status) MTHELL_ENGINE_SYMBOL(mt_router_status);
void MTHELL_ENGINE_NAME(mt_router_set_dc_addresses)(MTEngine *engine, const MTRouterDcAddress *addresses, size_t count) MTHELL_ENGINE_SYMBOL(mt_router_set_dc_addresses);

/* Phones nearby (ABI 6). */
void MTHELL_ENGINE_NAME(mt_engine_set_nearby)(MTEngine *engine, uint8_t internet, const MTNearbyPeer *peers, size_t count) MTHELL_ENGINE_SYMBOL(mt_engine_set_nearby);
uint8_t MTHELL_ENGINE_NAME(mt_relay_configure)(MTEngine *engine, const MTRelayConfig *config) MTHELL_ENGINE_SYMBOL(mt_relay_configure);
uint64_t MTHELL_ENGINE_NAME(mt_relay_accept)(MTEngine *engine, MTString peer) MTHELL_ENGINE_SYMBOL(mt_relay_accept);
uint8_t MTHELL_ENGINE_NAME(mt_relay_status)(MTEngine *engine, MTRelayStatus *status) MTHELL_ENGINE_SYMBOL(mt_relay_status);

/* Event payloads. */
const uint8_t *MTHELL_ENGINE_NAME(mt_buffer_data)(const MTBuffer *buffer) MTHELL_ENGINE_SYMBOL(mt_buffer_data);
size_t MTHELL_ENGINE_NAME(mt_buffer_length)(const MTBuffer *buffer) MTHELL_ENGINE_SYMBOL(mt_buffer_length);
void MTHELL_ENGINE_NAME(mt_buffer_free)(MTBuffer *buffer) MTHELL_ENGINE_SYMBOL(mt_buffer_free);

#ifdef __cplusplus
}
#endif

#endif
