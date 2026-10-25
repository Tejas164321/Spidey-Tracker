import re

with open('assets/images/spider_web_mesh.svg', 'r') as f:
    content = f.read()

# Extract paths
pattern = r'<path\s+d="([^"]+)"\s+stroke-width="([^"]+)"'
matches = re.findall(pattern, content)

print(f"Found {len(matches)} paths in web mesh SVG")

rays = []
arcs = []

for d, sw in matches:
    sw_val = float(sw)
    # Parse d
    # formats:
    # M573.758 313.097H1144.76
    # M574.709 313.352L1069.21 598.852
    # M575.661 315V886
    d = d.strip()
    if 'H' in d:
        parts = d.split('H')
        start = parts[0][1:].split()
        x1, y1 = float(start[0]), float(start[1])
        x2, y2 = float(parts[1]), y1
    elif 'V' in d:
        parts = d.split('V')
        start = parts[0][1:].split()
        x1, y1 = float(start[0]), float(start[1])
        x2, y2 = x1, float(parts[1])
    elif 'L' in d:
        parts = d.split('L')
        start = parts[0][1:].split()
        end = parts[1].split()
        x1, y1 = float(start[0]), float(start[1])
        x2, y2 = float(end[0]), float(end[1])
    else:
        print("Unknown format:", d)
        continue

    item = (x1, y1, x2, y2, sw_val)
    if sw_val > 3.0:
        rays.append(item)
    else:
        arcs.append(item)

print(f"Rays (thick): {len(rays)}, Web Rings (thin): {len(arcs)}")

# Generate Dart segment list
print("\n--- DART CODE ---")
lines = []
lines.append("class _WebLine {")
lines.append("  final double x1, y1, x2, y2, strokeWidth;")
lines.append("  const _WebLine(this.x1, this.y1, this.x2, this.y2, this.strokeWidth);")
lines.append("}")
lines.append("")
lines.append("const List<_WebLine> _kWebMeshSegments = [")
for x1, y1, x2, y2, sw in (rays + arcs):
    lines.append(f"  _WebLine({x1}, {y1}, {x2}, {y2}, {sw}),")
lines.append("];")

with open('assets/images/web_mesh_dart.txt', 'w') as out:
    out.write("\n".join(lines))

print("Saved to assets/images/web_mesh_dart.txt")
