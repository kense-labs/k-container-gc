namespace container_gc;
import std;
struct Blob { digest: u8[..71], size: i64, last_used: i64, lease_until: i64, pinned: bool }
struct Edge { parent: i64, child: i64 }
struct Candidate { digest: u8[..71], size: i64 }
inline fn gc_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; } if rc == 1 { return "invalid inventory or clock"; } if rc == 2 { return "duplicate digest"; }
    if rc == 3 { return "unknown reference"; } return "byte count overflow";
}
inline fn canonical(s: const u8[:]) -> bool {
    if s.len != 71 || !starts_with(s, "sha256:") { return false; }
    for c in s[7..] { if !ascii::is_digit(c) && !(c >= 97 && c <= 102) { return false; } } return true;
}
// Plan only. Use one stable inventory snapshot for blobs, root indices,
// leases and references. The result is a set, not an ordered deletion list.
fn mark_unused(blobs: const Blob[:], refs: const Edge[:], roots: const i64[:], now: i64, grace: i64, out: Candidate[>..]&, total: i64&) -> i64 {
    if now < 0 || grace < 0 || blobs.len > 4096 || roots.len > 4096 || refs.len > 32768 { return 1; }
    var live: bool[>..] = []; var queue: i64[>..] = []; var heads: i64[>..] = []; var next: i64[>..] = [];
    for i in blobs.len {
        let item = blobs[i];
        if !canonical(item.digest) || item.size < 0 || item.last_used < 0 || item.last_used > now || item.lease_until < 0 { return 1; }
        for j in i { if blobs[j].digest[..] == item.digest[..] { return 2; } }
        let keep = item.pinned || item.lease_until > now || now - item.last_used < grace;
        heads.push(-1); live.push(keep); if keep { queue.push(i); }
    }
    for root in roots {
        if root < 0 || root >= blobs.len { return 3; }
        if !live[root] { live[root] = true; queue.push(root); }
    }
    for i in refs.len {
        let edge = refs[i];
        if edge.parent < 0 || edge.parent >= blobs.len || edge.child < 0 || edge.child >= blobs.len { return 3; }
        next.push(heads[edge.parent]); heads[edge.parent] = i;
    }
    var head = 0;
    while head < queue.len {
        var pos = heads[queue[head]]; head += 1;
        while pos >= 0 {
            let dst = refs[pos].child;
            if !live[dst] { live[dst] = true; queue.push(dst); }
            pos = next[pos];
        }
    }
    var sum = 0; var draft: Candidate[>..] = [];
    for i in blobs.len {
        if live[i] { continue; }
        if blobs[i].size > 9223372036854775807 - sum { return 4; }
        sum += blobs[i].size; draft.push(Candidate { blobs[i].digest, blobs[i].size });
    }
    out.clear(); for item in draft { out.push(item); } total = sum; return 0;
}
