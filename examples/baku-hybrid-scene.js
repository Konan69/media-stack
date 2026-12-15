// Baku (Blender 5.3) Psychoscript for the Hybrid demos:
//   - params.ice = true  -> Calving (3x3x3 beveled metallic/glacier lattice)
//   - params.ice = false -> Air Mail (16 folded paper gliders)
//
// Pass `params.outDir` (or default to `./out/`) for transparent RGBA PNG frames.
const ice = Boolean(params.ice);
const outDir = params.outDir || (ice ? './out/ice/' : './out/air/');

const s = C.scene;
s.frame_start = 1;
s.frame_end = 144;
s.render.fps = 24;
s.render.engine = 'BLENDER_EEVEE';
s.render.film_transparent = true;
s.render.image_settings.file_format = 'PNG';
s.render.image_settings.color_mode = 'RGBA';
s.eevee.taa_render_samples = 8;

const { cos, sin, PI } = Math;

function obj(n, d) {
  const o = D.objects.new(n, d);
  s.collection.objects.link(o);
  return o;
}

function aim(o, v) {
  o.rotation_euler = Vector(v).sub(o.location).to_track_quat('-Z', 'Y').to_euler();
}

const cam = obj('Camera', D.cameras.new('Camera'));
s.camera = cam;
cam.location = [0, -14, ice ? 3.6 : 1.1];
aim(cam, [0, 0, 0]);
cam.data.lens = 46;

const world = D.worlds.new('Studio');
s.world = world;
world.use_nodes = true;
world.node_tree.nodes.get('Background').inputs['Color'].default_value = ice
  ? [0.24, 0.35, 0.44, 1]
  : [0.68, 0.28, 0.19, 1];

function light(n, x, y, z, w, size, col) {
  const l = obj(n, D.lights.new(n, 'AREA'));
  l.location = [x, y, z];
  l.data.energy = w;
  l.data.shape = 'DISK';
  l.data.size = size;
  l.data.color = col;
  aim(l, [0, 0, 0]);
}

light('Dawn', -4, -4, 7, ice ? 1050 : 820, 5, ice ? [0.77, 0.91, 1] : [1, 0.72, 0.54]);
light('Rim', 2, 5, 3, 1500, 3, [1, 0.74, 0.42]);
light('Bounce', 5, -2, 0, 550, 4, [0.39, 0.63, 1]);

function mat(n, color, metal, rough, glow) {
  const m = D.materials.new(n);
  m.use_nodes = true;
  const p = m.node_tree.nodes.get('Principled BSDF');
  p.inputs['Base Color'].default_value = [...color, 1];
  p.inputs['Metallic'].default_value = metal;
  p.inputs['Roughness'].default_value = rough;
  if (glow) {
    p.inputs['Emission Color'].default_value = [1, 0.17, 0.017, 1];
    p.inputs['Emission Strength'].default_value = glow;
  }
  return m;
}

function key(o, f) {
  for (const k of ['location', 'rotation_euler', 'scale']) {
    o.keyframe_insert(k, { frame: f });
  }
}

if (ice) {
  const shell = mat('Glacier', [0.021, 0.115, 0.185], 0.81, 0.19, 0);
  const white = mat('Silver', [0.43, 0.68, 0.81], 0.77, 0.17, 0);
  const amber = mat('Ember', [0.95, 0.14, 0.012], 0.44, 0.25, 1.4);
  const pivot = obj('Axis', null);

  for (let i = -1; i <= 1; i++) {
    for (let j = -1; j <= 1; j++) {
      for (let k = -1; k <= 1; k++) {
        const id = 9 * i + 3 * j + k;
        bpy.ops.mesh.primitive_cube_add({ size: 0.81 });
        const o = C.object;
        o.name = 'Cell ' + id;
        o.parent = pivot;
        o.data.materials.append(
          id === 0 || Math.abs(id) === 3 ? amber : (i + j + k) % 2 === 0 ? white : shell
        );
        const b = o.modifiers.new('Machined edge', 'BEVEL');
        b.width = 0.064;
        b.segments = 4;

        for (const [f, d, roll] of [
          [1, 1.35, 1.9],
          [32, 0.835, 0],
          [54, 0.835, 0],
          [83, 1.28, 1.57],
          [101, 1.28, 1.57],
          [125, 0.838, 3.14159],
          [144, 0.838, 3.14159],
        ]) {
          const n = f === 1 ? 1.4 : 1;
          o.location = [i * d * n, j * d * n, k * d * n];
          o.rotation_euler = [roll * (j + 1), roll * i, roll * k];
          o.scale = [1, 1, 1];
          key(o, f);
        }
      }
    }
  }

  for (const [f, z, r] of [
    [1, 0.14, -0.65],
    [32, 0.38, 0.36],
    [54, 0.44, 0.68],
    [83, 0.1, 1.64],
    [101, 0.15, 2.1],
    [125, 0.33, 3.62],
    [144, 0.37, 3.93],
  ]) {
    pivot.location = [0, 0, z];
    pivot.rotation_euler = [0.12 * sin(f * 0.05), 0.19 * cos(f * 0.056), r];
    key(pivot, f);
  }
} else {
  const ivory = mat('Rice paper', [0.98, 0.88, 0.72], 0.0, 0.62, 0);
  const orange = mat('Vermilion', [0.94, 0.042, 0.009], 0.06, 0.41, 0);

  for (let i = 0; i < 16; i++) {
    const m = D.meshes.new('Fold');
    m.from_pydata(
      [
        [1.48, 0, 0],
        [-1, -0.98, 0.16],
        [-0.77, -0.105, 0.02],
        [-0.9, 0, -0.38],
        [-0.77, 0.105, 0.02],
        [-1, 0.98, 0.16],
      ],
      [],
      [
        [0, 2, 1],
        [0, 3, 2],
        [0, 4, 3],
        [0, 5, 4],
      ]
    );
    m.update();

    const o = obj('Glider ' + i, m);
    m.materials.append(i === 0 || i % 5 === 0 ? orange : ivory);
    const b = o.modifiers.new('Folded stock', 'SOLIDIFY');
    b.thickness = 0.014;

    const h = i === 0 ? 1.15 : 0.25 + 0.15 * (1 + sin(17 * i));
    for (let f = 1; f <= 151; f += 5) {
      const u = (f - 1) / 144;
      if (i === 0) {
        o.location = [
          -6 + 12.25 * u,
          -2.45 + 3.5 * sin(PI * u),
          0.9 * sin(PI * 2 * u - 1.8) + 0.2,
        ];
        o.rotation_euler = [
          0.34 + 0.67 * sin(PI * 2 * u + 0.7),
          -0.25 * cos(PI * 2 * u - 1.8),
          0.58 * cos(u * PI) - 0.35,
        ];
      } else {
        const w = u - 0.035 * i + 0.08 * sin(8 * i);
        o.location = [
          -8.6 + 21 * w,
          1.5 + (i % 4) * 1.7,
          2.34 * sin(i * 8.4) + 1.15 * sin(5 * w + i),
        ];
        o.rotation_euler = [
          0.72 * cos(5 * w + i),
          0.18 * sin(i + 3 * w),
          -0.3 + 0.56 * sin(i * 3.8 + w * 5),
        ];
      }
      o.scale = [h, h, h];
      key(o, f);
    }
  }
}

s.frame_set(48);
await ba.session.save({ path: outDir + 'shot.blend' });
