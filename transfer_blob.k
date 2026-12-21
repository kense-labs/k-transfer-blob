namespace transfer_blob;
import std;
import .internal.transfer_blob_core;

struct BlobHandle {
    ok:       bool = false,
    rc:       i64  = 0,
    scheme:   i64  = 0,
    writable: bool = false,
    key_len:  i64  = 0,
}

inline fn blob_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "malformed_blob_uri"; }
    if rc == 2 { return "unsupported_blob_scheme"; }
    if rc == 3 { return "invalid_bucket_or_unsafe_key"; }
    if rc == 4 { return "write_forbidden_on_readonly_store"; }
    return "unknown_blob_error";
}

inline fn open_blob(uri: const u8[:], write_mode: bool, read_only: bool) -> BlobHandle {
    var sep: i64 = -1;
    var i:   i64 = 0;
    while i + 2 < uri.len {
        if uri[i] == 58 && uri[i + 1] == 47 && uri[i + 2] == 47 {
            sep = i;
            break;
        }
        i += 1;
    }
    if sep <= 0 {
        return BlobHandle { ok: false, rc: 1, .. };
    }
    let sc = transfer_blob_core::scheme_id(uri[..sep]);
    if sc == 0 {
        return BlobHandle { ok: false, rc: 2, .. };
    }
    let rest = transfer_blob_core::_k_sub(uri[..], sep + 3, uri.len);
    var slash: i64 = -1;
    for j in rest.len {
        if rest[j] == 47 { slash = j; break; }
    }
    if slash <= 0 || slash + 1 >= rest.len {
        return BlobHandle { ok: false, rc: 1, .. };
    }
    let bucket = rest[..slash];
    let key = rest[slash + 1..];
    if !transfer_blob_core::valid_bucket(bucket) || !transfer_blob_core::safe_key(key) {
        return BlobHandle { ok: false, rc: 3, .. };
    }
    if write_mode && read_only {
        return BlobHandle { ok: false, rc: 4, scheme: sc, .. };
    }
    return BlobHandle { ok: true, rc: 0, scheme: sc, writable: write_mode, key_len: key.len };
}
