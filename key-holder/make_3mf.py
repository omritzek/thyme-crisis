"""Pack ASCII STL parts into one 3MF (opens in Bambu Studio) with one object per part.

Usage: python3 make_3mf.py out.3mf "Name=part.stl@x,y" ["Name=part.stl@x,y" ...]
x, y is where the centre of the part lands on the build plate, in millimetres.
"""
import sys
import zipfile


def read_stl(path):
    verts, index, tris, cur = [], {}, [], []
    with open(path) as f:
        for line in f:
            line = line.strip()
            if not line.startswith("vertex"):
                continue
            v = tuple(round(float(x), 5) for x in line.split()[1:4])
            if v not in index:
                index[v] = len(verts)
                verts.append(v)
            cur.append(index[v])
            if len(cur) == 3:
                if len(set(cur)) == 3:
                    tris.append(cur)
                cur = []
    return verts, tris


def main(out, specs):
    objects, items = [], []
    for i, spec in enumerate(specs, start=1):
        name, rest = spec.split("=", 1)
        path, pos = rest.rsplit("@", 1)
        x, y = (float(n) for n in pos.split(","))
        verts, tris = read_stl(path)
        xs, ys, zs = zip(*verts)
        cx, cy, z0 = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, min(zs)
        vtxt = "".join(
            f'<vertex x="{a - cx:.5f}" y="{b - cy:.5f}" z="{c - z0:.5f}"/>' for a, b, c in verts
        )
        ttxt = "".join(f'<triangle v1="{a}" v2="{b}" v3="{c}"/>' for a, b, c in tris)
        objects.append(
            f'<object id="{i}" name="{name}" type="model"><mesh>'
            f"<vertices>{vtxt}</vertices><triangles>{ttxt}</triangles></mesh></object>"
        )
        items.append(f'<item objectid="{i}" transform="1 0 0 0 1 0 0 0 1 {x} {y} 0"/>')
        print(f"{name}: {len(verts)} vertices, {len(tris)} triangles")

    model = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<model unit="millimeter" xml:lang="en-US" '
        'xmlns="http://schemas.microsoft.com/3dmanufacturing/core/2015/02">'
        f'<resources>{"".join(objects)}</resources><build>{"".join(items)}</build></model>'
    )
    content_types = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="model" ContentType="application/vnd.ms-package.3dmanufacturing-3dmodel+xml"/>'
        "</Types>"
    )
    rels = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
        '<Relationship Target="/3D/3dmodel.model" Id="rel0" '
        'Type="http://schemas.microsoft.com/3dmanufacturing/2013/01/3dmodel"/>'
        "</Relationships>"
    )
    with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", content_types)
        z.writestr("_rels/.rels", rels)
        z.writestr("3D/3dmodel.model", model)


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2:])
