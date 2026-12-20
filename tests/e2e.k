import std;
import image_dds from "..";

fn main() {
    var h = image_dds::DdsHeader { magic_ok: true, header_size: 124, width: 8, height: 8, mip_count: 4 };
    let r = image_dds::read_texture("DXT1", h);
    assert(r.ok && r.rc == 0 && r.block_size == 8 && r.total_bytes == 32 + 8 + 8 + 8);

    var bad = image_dds::DdsHeader { magic_ok: true, header_size: 124, width: 8, height: 8, mip_count: 5 };
    let e = image_dds::read_texture("DXT1", bad);
    assert(!e.ok && e.rc == 4);
    assert(image_dds::dds_diagnostic(e.rc) == "mip_count_exceeds_chain");

    var h2 = image_dds::DdsHeader { magic_ok: true, header_size: 124, width: 4, height: 4, mip_count: 2 };
    let r2 = image_dds::read_texture("DXT5", h2);
    assert(r2.ok && r2.block_size == 16 && r2.total_bytes == 32);
    assert(image_dds::dds_diagnostic(0) == "ok");
    assert(image_dds::dds_diagnostic(1) == "invalid_dds_header");
    assert(image_dds::dds_diagnostic(2) == "unsupported_texture_format");
    assert(image_dds::dds_diagnostic(3) == "invalid_dimensions");
    assert(image_dds::dds_diagnostic(4) == "mip_count_exceeds_chain");
    assert(image_dds::dds_diagnostic(99) == "unknown_error");
    var cov_s_1 = image_dds::DdsHeader { magic_ok: false, header_size: 124, width: 8, height: 8, mip_count: 4 };
    let cov_r_1 = image_dds::read_texture("DXT1", cov_s_1);
    assert(!cov_r_1.ok && cov_r_1.rc == 1);
    var cov_s_2 = image_dds::DdsHeader { magic_ok: true, header_size: 124, width: 0, height: 8, mip_count: 4 };
    let cov_r_2 = image_dds::read_texture("DXT1", cov_s_2);
    assert(!cov_r_2.ok && cov_r_2.rc == 3);
    let cov_e2 = image_dds::read_texture("XXXX", h);
    assert(!cov_e2.ok && cov_e2.rc == 2);
    var cov_rgba = image_dds::DdsHeader { magic_ok: true, header_size: 124, width: 4, height: 4, mip_count: 2 };
    let cov_rr = image_dds::read_texture("RGBA", cov_rgba);
    assert(cov_rr.ok && cov_rr.block_size == 4 && cov_rr.total_bytes == 80);
    print("E2E OK");
}
