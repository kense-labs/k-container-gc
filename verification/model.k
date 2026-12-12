import std;
import container_gc from "..";
fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}
fn main() {
    let ids = ["sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa", "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb", "sha256:cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc"];
    var k = 0;
    for edges in 64 { for mask in 8 { for mode in 3 {
        var blobs: container_gc::Blob[>..] = []; var refs: container_gc::Edge[>..] = []; var roots: i64[>..] = [];
        var reach: i64[3]                  = [1, 2, 4]; var bit = 0;
        for i in 3 {
            blobs.push(container_gc::Blob { ids[i], 1 << i, if i == 0 { 8 } else { 0 }, if i == 1 { 10 } else { 0 }, false });
            if (mask & (1 << i)) != 0 { roots.push(i); }
            for j in 3 {
                if i == j { continue; }
                if (edges & (1 << bit)) != 0 { refs.push(container_gc::Edge { i, j }); reach[i] |= 1 << j; }
                bit += 1;
            }
        }
        if mode == 2 { refs.push(container_gc::Edge { 0, 3 }); }
        for mid in 3 { for i in 3 { if (reach[i] & (1 << mid)) != 0 { reach[i] |= reach[mid]; } } }
        var keep = if mode == 1 { mask | 3 } else { mask };
        for i in 3 { if (keep & (1 << i)) != 0 { keep |= reach[i]; } }
        var out: container_gc::Candidate[>..] = [container_gc::Candidate { "saved", 8 }]; var sum = 99;
        let rc = container_gc::mark_unused(blobs, refs, roots, if mode == 1 { 9 } else { 10 }, 2, out, sum);
        var post = rc == 3 && sum == 99 && out.len == 1 && out[0].digest[..] == "saved";
        if mode != 2 {
            post = sum == 7 - keep; var n = 0;
            for i in 3 { if (keep & (1 << i)) == 0 { post = post && n < out.len && out[n].digest[..] == ids[i] && out[n].size == 1 << i; n += 1; } }
            post = post && n == out.len;
        }
        law(k, mode != 2, rc == 0, post); k += 1;
    } } }
}
