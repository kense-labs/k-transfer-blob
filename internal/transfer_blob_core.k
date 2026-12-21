namespace transfer_blob_core;
import std;

inline fn _k_sub(b: const u8[:], a: i64, c: i64) -> const u8[:] {
    let lo = if a < 0 { 0 } else if a > b.len { b.len } else { a };
    let hi = if c < lo { lo } else if c > b.len { b.len } else { c };
    return b[lo..hi];
}
// Scheme ID: 1=s3, 2=gs, 3=mem, 0=unsupported
inline fn scheme_id(s: const u8[:]) -> i64 {
    if s == "s3" { return 1; }
    if s == "gs" { return 2; }
    if s == "mem" { return 3; }
    return 0;
}

inline fn valid_bucket(b: const u8[:]) -> bool {
    if b.len < 3 || b.len > 63 { return false; }
    for i in b.len {
        let c = b[i];
        let ok = (c >= 97 && c <= 122) || (c >= 48 && c <= 57) || c == 45;
        if !ok { return false; }
    }
    return true;
}

inline fn safe_key(k: const u8[:]) -> bool {
    if k.len == 0 || k[0] == 47 { return false; }
    for i in k.len {
        if k[i] == 0 { return false; }
        if i + 1 < k.len && k[i] == 46 && k[i + 1] == 46 { return false; }
    }
    return true;
}
