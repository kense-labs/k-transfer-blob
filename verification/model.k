import std;
import transfer_blob from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    let uris = ["s3://bkt/a/b", "gs://bkt/x", "http://bkt/x", "s3://bkt/../x", "bad"];
    for ui in 5 {
        for wm in 2 {
            for ro in 2 {
                let r = transfer_blob::open_blob(uris[ui], wm == 1, ro == 1);
                let exp = ui < 2 && !(wm == 1 && ro == 1);
                let post = if exp {
                    r.rc == 0 && r.scheme == ui + 1 && r.writable == (wm == 1) && r.key_len > 0
                } else {
                    r.rc != 0 && !r.writable
                };
                law(idx, exp, r.ok, post);
                idx += 1;
            }
        }
    }
}
