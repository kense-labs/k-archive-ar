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

inline fn is_ar_archive(buf: const u8[:]) -> bool {
    return buf.len >= 8
        && buf[0] == 33 && buf[1] == 60 && buf[2] == 97 && buf[3] == 114
        && buf[4] == 99 && buf[5] == 104 && buf[6] == 62 && buf[7] == 10;
}

inline fn read_member_at(buf: const u8[:], offset: i64, max_size: i64, out: ArMember&) -> i64 {
    out.name = "";
    out.size = 0;
    out.data_off = 0;
    out.next_off = 0;
    if offset < 8 || offset + 60 > buf.len {
        return 4;
    }
    if buf[offset + 58] != 96 || buf[offset + 59] != 10 {
        return 2;
    }
    let sz, ok_s = archive_ar_core::parse_dec_padded(buf[offset + 48..offset + 58]);
    if !ok_s || sz < 0 || sz > max_size {
        return 3;
    }
    let padded = if (sz & 1) == 1 { sz + 1 } else { sz };
    let data_off = offset + 60;
    if data_off + sz > buf.len {
        return 4;
    }
    let nm = archive_ar_core::trim_name(buf[offset..offset + 16]);
    out.name = nm;
    out.size = sz;
    out.data_off = data_off;
    out.next_off = data_off + padded;
    return 0;
}

inline fn read_member(buf: const u8[:], max_size: i64, out: ArMember&) -> i64 {
    out.name = "";
    out.size = 0;
    out.data_off = 0;
    out.next_off = 0;
    if buf.len < 68 || !is_ar_archive(buf) {
        return 1;
    }
    return read_member_at(buf, 8, max_size, out);
}

inline fn encode_header(name: const u8[:], size: i64, out: u8[:]) -> i64 {
    if out.len < 60 {
        return 4;
    }
    if name.len == 0 || name.len > 15 || size < 0 {
        return 3;
    }
    for i in 58 {
        out[i] = 32;
    }
    for i in name.len {
        out[i] = name[i];
    }
    out[name.len] = 47;
    if !archive_ar_core::write_dec_padded(out, 48, 10, size) {
        return 3;
    }
    out[58] = 96;
    out[59] = 10;
    return 0;
}

inline fn encode_archive(name: const u8[:], payload: const u8[:], out: u8[:], out_len: i64&) -> i64 {
    out_len = 0;
    let padded = if (payload.len & 1) == 1 { payload.len + 1 } else { payload.len };
    let total = 68 + padded;
    if total > out.len {
        return 4;
    }
    out[0] = 33; out[1] = 60; out[2] = 97; out[3] = 114;
    out[4] = 99; out[5] = 104; out[6] = 62; out[7] = 10;
    let rc = encode_header(name, payload.len, out[8..68]);
    if rc != 0 {
        return rc;
    }
    for i in payload.len {
        out[68 + i] = payload[i];
    }
    if (payload.len & 1) == 1 {
        out[68 + payload.len] = 10;
    }
    out_len = total;
    return 0;
}
