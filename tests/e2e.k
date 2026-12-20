import std;
import archive_ar from "..";

fn main() {
    var buf = str("!<arch>\n");
    buf.append("lib.o/          "); // 16 bytes name
    for i in 32 { buf.push(32); } // mtime/uid/gid/mode
    buf.append("5         "); // 10 bytes size
    buf.push(96);
    buf.push(10);
    buf.append("hello\n");

    var m = archive_ar::ArMember { .. };
    assert(archive_ar::read_member(buf[..], 64, m) == 0);
    assert(m.name[..] == "lib.o" && m.size == 5 && m.data_off == 68 && m.next_off == 74);

    var bad = str(buf[..]);
    bad[66] = 32;
    let rc_b = archive_ar::read_member(bad[..], 64, m);
    assert(rc_b == 2 && archive_ar::ar_diagnostic(rc_b) == "invalid_member_trailer");

    // Invalid magic, leading-space size, non-digit size, truncated member & diagnostics
    assert(archive_ar::read_member("bad", 64, m) == 1);
    var lspace = str(buf[..]);
    lspace[56] = 32;
    lspace[57] = 53;
    assert(archive_ar::read_member(lspace[..], 64, m) == 0 && m.size == 5);
    var bad_sz = str(buf[..]);
    bad_sz[56] = 120;
    assert(archive_ar::read_member(bad_sz[..], 64, m) == 3);
    assert(archive_ar::read_member(buf[..70], 64, m) == 4);
    assert(archive_ar::ar_diagnostic(3) == "invalid_member_size");
    assert(archive_ar::ar_diagnostic(4) == "truncated_member");
    print("E2E OK");
}
