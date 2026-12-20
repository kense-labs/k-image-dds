import std;
import image_dds from "..";

fn law(index: i64, expected: bool, actual: bool, post: bool) {
    print(index, " ", if expected { 1 } else { 0 }, " ", if actual { 1 } else { 0 }, " ", if post { 1 } else { 0 });
}

fn main() {
    var idx: i64 = 0;
    for fi in 0..2 {
        for mips in 0..6 {
            for hdr_ok in 0..2 {
                let fmt = if fi == 0 { "DXT1" } else { "NOPE" };
                var h = image_dds::DdsHeader { magic_ok: hdr_ok == 1, header_size: 124, width: 8, height: 8, mip_count: mips };
                let res = image_dds::read_texture(fmt, h);
                let exp = (hdr_ok == 1) && (fi == 0) && (mips >= 1 && mips <= 4);
                let post = if exp {
                    res.rc == 0 && res.block_size == 8 && res.total_bytes > 0
                } else {
                    res.rc > 0 && res.total_bytes == 0
                };
                law(idx, exp, res.ok, post);
                idx += 1;
            }
        }
    }
}
