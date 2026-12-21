namespace image_dds_core;

import std;

inline fn block_bytes(fmt: const u8[:]) -> i64 {
    if fmt == "DXT1" { return 8; }
    if fmt == "DXT3" || fmt == "DXT5" || fmt == "BC7 " { return 16; }
    if fmt == "RGBA" { return 4; }
    return 0;
}

inline fn max_mip_levels(w: i64, h: i64) -> i64 {
    var d = if w > h { w } else { h };
    var levels: i64 = 1;
    while d > 1 {
        d /= 2;
        levels += 1;
    }
    return levels;
}

inline fn mip_chain_bytes(w: i64, h: i64, mips: i64, fmt: const u8[:]) -> i64 {
    let blk = block_bytes(fmt);
    let is_rgba = fmt == "RGBA";
    var cw = w;
    var ch = h;
    var total: i64 = 0;
    for _ in 0..mips {
        if is_rgba {
            total += cw * ch * 4;
        } else {
            let bw = (cw + 3) / 4;
            let bh = (ch + 3) / 4;
            total += bw * bh * blk;
        }
        cw = if cw > 1 { cw / 2 } else { 1 };
        ch = if ch > 1 { ch / 2 } else { 1 };
    }
    return total;
}
