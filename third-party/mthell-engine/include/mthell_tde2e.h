/*
 * mthell_tde2e.h — Telenok's group call end-to-end encryption (garvis crates/telegram/mthell-tde2e,
 * src/ffi.rs): Telegram's tde2e (call blockchain, shared key, packet encryption, emoji
 * verification) in Rust, wire-compatible with tdlib.
 *
 * Linked into mthell's engine archive by mthell-engine-ffi's `tde2e` feature. Every function
 * returning int32_t gives 0 or a tde2e error code (tdlib's e2e_errors.h numbers: 102 invalid
 * input, 103 unknown key id, 601 call failed, ...). Bytes the library returns are freed with
 * mthell_tde2e_bytes_free. A call handle may be used from several threads (it locks inside).
 *
 * Blocks and broadcasts from the server come with the constructor id + 1 (the server's form);
 * blocks and broadcasts the library makes are in local form and go to the server as they are.
 */
#ifndef MTHELL_TDE2E_H
#define MTHELL_TDE2E_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef struct MthellTde2eBytes {
    uint8_t *data;
    size_t len;
} MthellTde2eBytes;

typedef struct MthellTde2eCall MthellTde2eCall;

void mthell_tde2e_bytes_free(MthellTde2eBytes bytes);

/* A new Ed25519 key in the process keychain: its id and 32-byte public key. */
int32_t mthell_tde2e_key_generate(int64_t *key_id, uint8_t *public_key);
int32_t mthell_tde2e_key_destroy(int64_t key_id);

/* The first block of a new call with us alone; public_key is the key's own 32 bytes. */
int32_t mthell_tde2e_zero_block(int64_t key_id, const uint8_t *public_key, int64_t user_id, MthellTde2eBytes *out);
/* The block adding us on top of the server's last block (server form). */
int32_t mthell_tde2e_self_add_block(int64_t key_id, const uint8_t *public_key, int64_t user_id,
                                    const uint8_t *previous_block, size_t previous_block_len, MthellTde2eBytes *out);

/* A call on the server's last block; NULL on failure (*error, if not NULL, gets the code).
 * One key makes at most one call per process. */
MthellTde2eCall *mthell_tde2e_call_create(int64_t key_id, int64_t user_id, const uint8_t *last_block,
                                          size_t last_block_len, int32_t *error);
void mthell_tde2e_call_free(MthellTde2eCall *call);

/* A block from the server; one that does not apply fails the call for good (601 afterwards). */
int32_t mthell_tde2e_call_apply_block(const MthellTde2eCall *call, const uint8_t *block, size_t len);
/* A participant's verification broadcast from the server. */
int32_t mthell_tde2e_call_apply_broadcast(const MthellTde2eCall *call, const uint8_t *message, size_t len);
/* Our next broadcast to send; out->len == 0 when there is none left. */
int32_t mthell_tde2e_call_next_outbound(const MthellTde2eCall *call, MthellTde2eBytes *out);
/* The 64-byte emoji hash once everyone revealed; empty before. */
int32_t mthell_tde2e_call_emoji_hash(const MthellTde2eCall *call, MthellTde2eBytes *out);

/* The current participants: fills up to capacity entries (NULL arrays are skipped; public_keys
 * takes 32 bytes per entry) and returns their number (0 for a failed call). */
size_t mthell_tde2e_call_participants(const MthellTde2eCall *call, int64_t *user_ids, uint8_t *public_keys,
                                      int32_t *permissions, size_t capacity);
/* Seconds each participant took to commit plus reveal this round; returns their number. */
size_t mthell_tde2e_call_latencies(const MthellTde2eCall *call, int64_t *user_ids, double *seconds, size_t capacity);

/* A block removing these users from the current state, with a new shared key. */
int32_t mthell_tde2e_call_remove_participants_block(const MthellTde2eCall *call, const int64_t *user_ids, size_t count,
                                                    MthellTde2eBytes *out);

/* Media packets: plaintext_prefix_len leading bytes stay in clear (authenticated). */
int32_t mthell_tde2e_call_encrypt(const MthellTde2eCall *call, int32_t channel_id, const uint8_t *data, size_t len,
                                  size_t plaintext_prefix_len, MthellTde2eBytes *out);
int32_t mthell_tde2e_call_decrypt(const MthellTde2eCall *call, int64_t user_id, const uint8_t *data, size_t len,
                                  MthellTde2eBytes *out);

#ifdef __cplusplus
}
#endif

#endif
