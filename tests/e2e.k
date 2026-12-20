import std;
import transfer_blob from "..";

fn main() {
    // 01: open s3 read and gs write handles
    let r1 = transfer_blob::open_blob("s3://data-prod/logs/2026.bin", false, true);
    assert(r1.ok && r1.scheme == 1 && !r1.writable && r1.key_len == 13);
    let r2 = transfer_blob::open_blob("gs://cache-01/item", true, false);
    assert(r2.ok && r2.scheme == 2 && r2.writable);

    // 02: diagnostics for readonly write, unsupported scheme, traversal key
    let e1 = transfer_blob::open_blob("s3://data-prod/a", true, true);
    assert(!e1.ok && e1.rc == 4 && transfer_blob::blob_diagnostic(e1.rc) == "write_forbidden_on_readonly_store");
    let e2 = transfer_blob::open_blob("ftp://data-prod/a", false, false);
    assert(!e2.ok && e2.rc == 2 && transfer_blob::blob_diagnostic(e2.rc) == "unsupported_blob_scheme");
    let e3 = transfer_blob::open_blob("mem://ns1/../secret", false, false);
    assert(!e3.ok && e3.rc == 3 && transfer_blob::blob_diagnostic(e3.rc) == "invalid_bucket_or_unsafe_key");

    // 03: mem:// write succeeds when not read_only
    let r3 = transfer_blob::open_blob("mem://ns1/k", true, false);
    assert(r3.ok && r3.scheme == 3 && r3.writable);
    // diagnostic coverage
    assert(transfer_blob::blob_diagnostic(0) == "ok");
    assert(transfer_blob::blob_diagnostic(1) == "malformed_blob_uri");
    assert(transfer_blob::blob_diagnostic(2) == "unsupported_blob_scheme");
    assert(transfer_blob::blob_diagnostic(3) == "invalid_bucket_or_unsafe_key");
    assert(transfer_blob::blob_diagnostic(4) == "write_forbidden_on_readonly_store");
    assert(transfer_blob::blob_diagnostic(99) == "unknown_blob_error");
    assert(transfer_blob::blob_diagnostic(-1) == "unknown_blob_error");
    // edge coverage
    let e4 = transfer_blob::open_blob("no-scheme", false, false);
    assert(!e4.ok && e4.rc == 1 && transfer_blob::blob_diagnostic(e4.rc) == "malformed_blob_uri");
    let e5 = transfer_blob::open_blob("s3://bucket-only", false, false);
    assert(!e5.ok && e5.rc == 1);
    print("E2E OK");
}
