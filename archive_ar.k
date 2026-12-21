namespace archive_ar;

import std;
import .internal.archive_ar_core;

struct ArMember {
    name:     u8[..16] = "",
    size:     i64      = 0,
    data_off: i64      = 0,
    next_off: i64      = 0,
}

inline fn ar_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_ar_magic"; }
    if rc == 2 { return "invalid_member_trailer"; }
    if rc == 3 { return "invalid_member_size"; }
    return "truncated_member";
}

inline fn read_member(buf: const u8[:], max_size: i64, out: ArMember&) -> i64 {
    out = ArMember { .. };
    if buf.len < 68 || !starts_with(buf, "!<arch>\n") {
        return 1;
    }
    // Member header at 8..68; trailer at 66..68 must be "`\n" (96, 10)
    if buf[66] != 96 || buf[67] != 10 {
        return 2;
    }
    let sz, ok_s = archive_ar_core::parse_dec_padded(buf[56..66]);
    if !ok_s || sz < 0 || sz > max_size {
        return 3;
    }
    let padded = if (sz & 1) == 1 { sz + 1 } else { sz };
    if 68 + sz > buf.len {
        return 4;
    }
    let nm = archive_ar_core::trim_name(buf[8..24]);
    out = ArMember { name: nm, size: sz, data_off: 68, next_off: 68 + padded };
    return 0;
}
