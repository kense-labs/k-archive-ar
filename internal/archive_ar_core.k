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

inline fn trim_name(s: const u8[:]) -> const u8[:] {
    var end = s.len;
    while end > 0 && (s[end - 1] == 32 || s[end - 1] == 47) {
        end -= 1;
    }
    return s[..end];
}
