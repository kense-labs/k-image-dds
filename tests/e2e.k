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
    print("E2E OK");
}
