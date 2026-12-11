// C ABI of the calls relay's local TURN endpoint (src/ffi.rs, feature `ffi`; docs/calls-relay.md §6).
//
// The endpoint owns one loopback UDP port per Telegram TURN server, the relay channels and the frames.
// The app owns the WebSocket to the relay (URLSessionWebSocketTask: iOS's own TLS, OD-279): frames for
// the relay arrive through `send`, frames from the relay go in through telenok_relay_endpoint_receive.
#ifndef TELENOK_RELAY_H
#define TELENOK_RELAY_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct TelenokRelayEndpoint TelenokRelayEndpoint;

// One frame for the relay (one WebSocket binary message). Called from the endpoint's threads until
// telenok_relay_endpoint_stop returns. `droppable`: DATA, which the transport may drop when its queue
// is full; OPEN is never droppable. `frame` is valid only during the call.
typedef void (*TelenokRelaySendCallback)(void *ctx, const uint8_t *frame, size_t len, bool droppable);

// Starts the endpoint for `dests` ("ip:port,ip:port", the call's TURN servers). NULL on a malformed list
// or a failed bind. `ctx` must stay valid for `send` until the endpoint is stopped.
TelenokRelayEndpoint *telenok_relay_endpoint_start(const char *dests, TelenokRelaySendCallback send, void *ctx);

// The number of local ports (= destinations).
size_t telenok_relay_endpoint_count(const TelenokRelayEndpoint *endpoint);

// The 127.0.0.1 UDP port standing for destination `index`, 0 if out of range.
uint16_t telenok_relay_endpoint_local_port(const TelenokRelayEndpoint *endpoint, size_t index);

// One binary WebSocket message from the relay. Not concurrently with telenok_relay_endpoint_stop.
void telenok_relay_endpoint_receive(const TelenokRelayEndpoint *endpoint, const uint8_t *frame, size_t len);

// A new WebSocket replaced the old one: channels open again on their next datagram.
void telenok_relay_endpoint_reset(const TelenokRelayEndpoint *endpoint);

// Datagrams carried so far, engine -> relay (`up`) and relay -> engine (`down`). Either may be NULL.
void telenok_relay_endpoint_stats(const TelenokRelayEndpoint *endpoint, uint64_t *up, uint64_t *down);

// Stops and frees the endpoint; blocks up to ~200 ms. `send` is not called after it returns.
void telenok_relay_endpoint_stop(TelenokRelayEndpoint *endpoint);

// Mode Auto: true if any of `dests` ("ip:port,...") answers a STUN Binding request over UDP within
// `timeout_ms`. Blocks: call it off the main thread.
bool telenok_relay_probe(const char *dests, uint32_t timeout_ms);

#ifdef __cplusplus
}
#endif

#endif
