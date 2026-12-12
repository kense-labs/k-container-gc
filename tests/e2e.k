import std;
import container_gc from "..";
fn main() {
    let a = "sha256:aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa";
    let b = "sha256:bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb";
    let c = "sha256:cccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccccc";
    let d = "sha256:dddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddddd";
    let all = [container_gc::Blob { a, 1, 1, 0, false }, container_gc::Blob { b, 2, 1, 10, false }, container_gc::Blob { c, 3, 0, 0, false }, container_gc::Blob { d, 4, 1, 0, true }];
    let links = [container_gc::Edge { 0, 2 }, container_gc::Edge { 1, 2 }, container_gc::Edge { 2, 0 }];
    var result: container_gc::Candidate[>..] = []; var total = 99;
    assert(container_gc::mark_unused(all, links, [0], 9, 2, result, total) == 0 && result.len == 0 && total == 0);
    assert(container_gc::mark_unused(all, links, [0], 10, 2, result, total) == 0 && result.len == 1 && result[0].digest[..] == b && total == 2);
    assert(container_gc::mark_unused(all, links, [4], 10, 2, result, total) == 3 && result.len == 1 && total == 2);
    var roots: i64[>..] = [];
    assert(container_gc::mark_unused(all, links, roots, 10, 2, result, total) == 0 && result.len == 3 && total == 6);
    let huge = container_gc::Blob { a, 9223372036854775807, 0, 0, false };
    assert(container_gc::mark_unused([huge, all[1]], links, roots, 12, 0, result, total) == 3);
    var none: container_gc::Edge[>..] = [];
    assert(container_gc::mark_unused([huge, all[1]], none, roots, 12, 0, result, total) == 4 && total == 6);
    assert(container_gc::mark_unused([huge, huge], none, roots, 12, 0, result, total) == 2);
    assert(container_gc::gc_diagnostic(3) == "unknown reference"); print("E2E OK");
}
