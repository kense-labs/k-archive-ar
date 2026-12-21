import std;
import archive_ar from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for mag_ok in 2 {
        for tr_ok in 2 {
            for sz in 2..6 {
                for trunc in 2 {
                    var b = str(if mag_ok == 1 { "!<arch>\n" } else { "!<bad!>\n" });
                    b.append("a.o/            ");
                    for i in 32 { b.push(32); }
                    b.push((48 + sz) as! u8);
                    b.append("         ");
                    b.push(if tr_ok == 1 { 96 } else { 33 });
                    b.push(10);
                    let pay = if trunc == 1 { sz - 1 } else { sz };
                    for i in pay { b.push(65); }
                    let expected = mag_ok == 1 && tr_ok == 1 && trunc == 0;
                    var m = archive_ar::ArMember { .. };
                    let rc = archive_ar::read_member(b[..], 32, m);
                    let actual = rc == 0;
                    let pad_n = if (sz % 2) == 1 { sz + 1 } else { sz };
                    let post = if expected {
                        m.name[..] == "a.o" && m.size == sz && m.next_off == 68 + pad_n
                    } else {
                        m.next_off == 0 && rc != 0
                    };
                    law(idx, expected, actual, post);
                    idx += 1;
                }
            }
        }
    }
    var enc: u8[128] = [0; 128];
    var elen: i64 = 0;
    let erc = archive_ar::encode_archive("mod.o", "hello", enc, elen);
    var m = archive_ar::ArMember { .. };
    let rrc = archive_ar::read_member_at(enc[0..elen], 8, 64, m);
    let rt_ok = erc == 0 && elen == 74 && rrc == 0 &&
                archive_ar::is_ar_archive(enc[0..elen]) &&
                m.name[..] == "mod.o" && m.size == 5 && m.next_off == 74;
    law(idx, true, erc == 0 && rrc == 0, rt_ok);
}
