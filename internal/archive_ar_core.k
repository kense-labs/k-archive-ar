namespace archive_ar_core;

import std;

inline fn parse_dec_padded(s: const u8[:]) -> i64, bool {
    var acc:    i64 = 0;
    var digits: i64 = 0;
    for i in s.len {
        let b = s[i];
        if b == 32 {
            if digits > 0 { break; }
            continue;
        }
        if b < 48 || b > 57 {
            return 0, false;
        }
        acc = acc * 10 + (b as i64 - 48);
        digits += 1;
    }
    return acc, digits > 0;
}

inline fn write_dec_padded(buf: u8[:], off: i64, width: i64, v: i64) -> bool {
    if v < 0 {
        return false;
    }
    var tmp: u8[20] = [0; 20];
    var n: i64 = 0;
    var x = v;
    if x == 0 {
        tmp[0] = 48;
        n = 1;
    } else {
        while x > 0 && n < 20 {
            let q = x / 10;
            tmp[n] = (48 + (x - q * 10)) as! u8;
            n += 1;
            x = q;
        }
    }
    if n > width {
        return false;
    }
    for i in n {
        buf[off + i] = tmp[n - 1 - i];
    }
    for i in n..width {
        buf[off + i] = 32;
    }
    return true;
}

inline fn trim_name(s: const u8[:]) -> const u8[:] {
    var end = s.len;
    while end > 0 && (s[end - 1] == 32 || s[end - 1] == 47) {
        end -= 1;
    }
    return s[..end];
}
