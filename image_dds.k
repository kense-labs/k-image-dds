namespace image_dds;

import std;
import .internal.image_dds_core;

struct DdsHeader {
    magic_ok:    bool = true,
    header_size: i64  = 124,
    width:       i64  = 16,
    height:      i64  = 16,
    mip_count:   i64  = 1,
}

struct DdsTexture {
    ok:          bool = false,
    rc:          i64  = 0,
    block_size:  i64  = 0,
    mip_count:   i64  = 0,
    total_bytes: i64  = 0,
}

inline fn dds_diagnostic(rc: i64) -> const u8[:] {
    if rc == 0 { return "ok"; }
    if rc == 1 { return "invalid_dds_header"; }
    if rc == 2 { return "unsupported_texture_format"; }
    if rc == 3 { return "invalid_dimensions"; }
    if rc == 4 { return "mip_count_exceeds_chain"; }
    return "unknown_error";
}

inline fn read_texture(fmt: const u8[:], req: DdsHeader&) -> DdsTexture {
    if !req.magic_ok || req.header_size != 124 {
        return DdsTexture { ok: false, rc: 1, .. };
    }
    let blk = image_dds_core::block_bytes(fmt);
    if blk == 0 {
        return DdsTexture { ok: false, rc: 2, .. };
    }
    if req.width <= 0 || req.height <= 0 || req.width > 16384 || req.height > 16384 {
        return DdsTexture { ok: false, rc: 3, .. };
    }
    let max_mips = image_dds_core::max_mip_levels(req.width, req.height);
    if req.mip_count <= 0 || req.mip_count > max_mips {
        return DdsTexture { ok: false, rc: 4, .. };
    }
    return DdsTexture {
        ok:          true,
        rc:          0,
        block_size:  blk,
        mip_count:   req.mip_count,
        total_bytes: image_dds_core::mip_chain_bytes(req.width, req.height, req.mip_count, fmt),
    };
}
