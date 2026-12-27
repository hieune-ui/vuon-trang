"""Blender --background --factory-startup --python tools/kit.py (project root).
Local Z is up. One static object per module, pivot on the floor."""
from math import cos, sin, pi, tau
from pathlib import Path
from random import Random
import bpy
import bmesh
from mathutils import Vector

rng = Random(41)
out = Path.cwd() / 'assets/models'
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete()
palette = {}
verts, faces, colors = [], [], []


def paint(hexcode):
    if hexcode not in palette:
        mat = bpy.data.materials.new(hexcode)
        mat.diffuse_color = [pow(int(hexcode[i:i+2], 16)/255, 2.2) for i in (0, 2, 4)] + [1]
        shader = mat.node_tree.nodes.get('Principled BSDF')
        shader.inputs['Base Color'].default_value = mat.diffuse_color
        shader.inputs['Roughness'].default_value = .76
        if hexcode in ('fa2314','d91810'):
            shader.inputs['Emission Color'].default_value = mat.diffuse_color
            shader.inputs['Emission Strength'].default_value = .25
        palette[hexcode] = mat
    return palette[hexcode]


def save(name):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    keys = list(dict.fromkeys(colors))
    for key in keys:
        mesh.materials.append(paint(key))
    for f, key in zip(mesh.polygons, colors):
        f.material_index = keys.index(key)
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bm.to_mesh(mesh)
    bm.free()
    if name == 'orchard_tree':
        mesh.update()
        for face in mesh.polygons:
            face.use_smooth = face.material_index > 0 and face.normal.z > -.65
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.export_scene.gltf(filepath=str(out / (name+'.glb')), use_selection=True,
                              export_format='GLB', export_animations=False)
    obj.select_set(False)
    verts.clear()
    faces.clear()
    colors.clear()


def loft(rings, color):
    n = len(rings[0])
    base = len(verts)
    for row, ring in enumerate(rings):
        verts.extend(ring)
        if row:
            for j in range(n):
                a = base + (row-1)*n
                b, c = a+j, a+(j+1)%n
                faces.append((b, c, c+n, b+n))
                colors.append(color)
    faces.extend([list(range(base, base+n))[::-1], list(range(len(verts)-n, len(verts)))])
    colors.extend([color]*2)


def beam(a, b, r, color, end=None, n=8):
    a, b = Vector(a), Vector(b)
    rot = (b-a).to_track_quat('Z','Y')
    loft([[p+rot @ Vector((size*cos(j*tau/n),size*sin(j*tau/n),0))
           for j in range(n)] for p,size in [(a,r),(b,r if end is None else end)]],color)


def slab(x,y,z,w,d,h,color,bevel=.025):
    b = min(bevel,h*.28,w*.15,d*.15)
    rings = []
    for dz, inset in [(0,b),(b,0),(h-b,0),(h,b)]:
        u,v = w/2-inset,d/2-inset
        rings.append([(x+i,y+j,z+dz) for i,j in [(-u+b,-v),(u-b,-v),(u,-v+b),
            (u,v-b),(u-b,v),(-u+b,v),(-u,v-b),(-u,-v+b)]])
    loft(rings,color)


def oval(center, size, color, n=10, rough=0, tilt=0):
    rings = []
    for t in [-1.48,-.81,-.24,.38,.94,1.48]:
        ring = []
        for j in range(n):
            a = tau*j/n + t*.14
            k = 1 + rough*rng.uniform(-1,1)
            x,y,z = size[0]*k*cos(t)*cos(a),size[1]*k*cos(t)*sin(a),size[2]*sin(t)*k
            ring.append(Vector(center)+Vector((x*cos(tilt)-z*sin(tilt),y,z*cos(tilt)+x*sin(tilt))))
        rings.append(ring)
    loft(rings,color)


# Double iron mullions, a curved intrados and fine radial glazing bars.
for side in [-1,1]:
    for u,r in [(4,.09),(3.78,.04)]:
        beam((side*u,0,0),(side*u,0,7.1),r,'839091')
        path = [(side*u*cos(j*pi/40),0,7.1+4.9*sin(j*pi/40)) for j in range(21)]
        for a,b in zip(path,path[1:]):
            beam(a,b,r,'839091',n=6)
    for j in range(1,5):
        a = j*pi/10
        x = side*4*cos(a)
        beam((x,0,7.1),(x,0,7.1+4.9*sin(a)),.023,'abb3ac')
    for z in (0,6.75,7.04):
        slab(side*3.9,0,z,.5,.36,.16,'899490')
for h in [3.6,7.1,7.29,9.1,10.6]:
    w = 4 if h<7.3 else 4*(1-((h-7.1)/4.9)**2)**.5
    beam((-w,0,h),(w,0,h),.036,'929e99')
beam((0,0,0),(0,0,12),.028,'a0aaa5')
save('glass_rib')

beam((0,0,0),(0,0,2.35),.2,'c0c1b5',.115)
for j in range(8):
    a = tau*j/8
    x,y = cos(a),sin(a)
    fork = (.68*x,.68*y,2.9+.23*sin(3*a))
    beam((0,0,1.7+.1*(j%3)),fork,.105,'c0c1b5',.065)
    for sign in [-1,1]:
        tip = (1.52*x+sign*.45*y,1.52*y-sign*.45*x,3.36+.15*cos(3*a))
        beam(fork,tip,.056,'d6d5c8',.025,n=6)
# Two overlapping umbrella crowns with a low, scalloped rim.
for x,y,z,w,h,c in [(-.18,.08,3.36,2.42,.84,'e8e8da'),(.34,-.16,3.91,1.88,.8,'f4f2e8')]:
    rings = []
    for radius,height in [(.28,-.14),(.91,-.06),(1,.1),(.85,.52),(.52,.87),(.16,1)]:
        ring = []
        for j in range(18):
            a = tau*j/18
            r = w*radius*(1+.03*sin(5*a+z))
            ring.append((x+r*cos(a),y+.88*r*sin(a),z+h*height+.09*radius*sin(3*a)))
        rings.append(ring)
    loft(rings,c)
save('orchard_tree')

# Flanged track and hanging service cables. Pendant pivot at the lens.
slab(0,0,-.12,22,.12,.24,'37474c')
for z in (-.16,.10):
    slab(0,0,z,22,.4,.06,'253439')
save('rail')

slab(0,0,2.18,.86,.55,.23,'293639')
beam((0,0,.22),(0,0,2.2),.057,'344247')
for x,depth,sag in [(-4.2,.10,.93),(-3.0,-.10,.69)]:
    slab(x,depth,2.27,.21,.28,.12,'293639')
    path = []
    for j in range(33):
        t = j/32
        path.append((x*(1-t),depth,2.32-2.05*t-4*sag*t*(1-t)))
    for a,b in zip(path,path[1:]):
        beam(a,b,.026,'293639',n=6)
save('pendant')


for z,w,h,c in [(0,1.86,.16,'707e80'),(.16,1.74,.23,'899798'),(.38,1.58,.66,'738286'),
                 (1.04,1.69,.13,'b1b8b1'),(1.17,1.51,.16,'859597'),(1.33,1.36,8.7,'79898a'),
                 (8.0,1.64,.22,'95a4a4'),(8.22,1.82,.18,'9fa9a6')]:
    slab(0,0,z,w,w*.72,h,c,.053)
for s in [-1,1]:
    for u in [-1,1]:
        beam((s*.56,u*.46,1.28),(s*.56,u*.46,8.1),.104,'a1afac')
        beam((s*.38,u*.49,1.32),(s*.38,u*.49,8.1),.026,'505f64')
    beam((s*.61,0,6.45),(s*2.25,0,8.14),.11,'819191')
front = colors.copy()
colors[:] = ['354449' if c!='505f64' else '263135' for c in front]
snapshot = verts.copy(), faces.copy()
save('foreground_pier')
verts.extend(snapshot[0])
faces.extend(snapshot[1])
colors.extend(front)
save('pier')

for z,w,h,c in [(0,3.75,.09,'667371'),(.09,4,.39,'b9c1bb'),(.48,4.09,.095,'d8d8cc')]:
    slab(0,0,z,w,1.46,h,c)
slab(0,0,.57,3.85,1.27,.03,'727d73')
for i in range(90):
    oval((rng.uniform(-1.86,1.86),rng.uniform(-.56,.56),.61),
         (.13,.095,rng.uniform(.09,.26)),'e4e6d8' if i%3 else 'b7c1b2',5,.22,rng.uniform(-1,1))
save('low_bed')

for j in range(3):
    for i in range(4):
        slab(i*1.5-2.25,j*1.65-1.65,-.32,1.494,1.644,.32,
             ['c2c6bd','c7c9bf','bfc4be'][(i+j)%3],.012)
slab(0,0,-.53,6,4.82,.21,'697777')
slab(0,0,-.66,6,4.99,.13,'9aa499')
slab(0,0,-4.66,6,4.8,4,'525f61')
save('paving')

for z,r,h,c in [(0,.29,.28,'354044'),(.28,.35,.07,'242e32'),(.35,.23,.31,'455355')]:
    beam((0,0,z),(0,0,z+h),r,c,n=16)
for s in [-1,1]:
    slab(s*.36,0,.18,.065,.12,.67,'344141')
save('lamp_head')

# Greenhouse airlock, sliding shutter and folding planter guard.
for side in [-1,1]:
    x = side*.78
    slab(x,0,0,.18,.48,3.37,'36464b')
    slab(x,0,0,.32,.62,.31,'253338')
    slab(x,-.25,.32,.055,.06,2.81,'91a4a8')
slab(0,0,3.14,1.95,.66,.28,'27373b')
slab(0,0,3.42,2.07,.75,.08,'647679')
slab(0,0,0,1.7,.74,.06,'91a4a8')
save('airlock')

slab(0,0,0,1.4,.14,3.17,'29383e')
for side in [-1,1]:
    slab(side*.34,-.09,.1,.64,.08,2.96,'45585d')
    slab(side*.34,-.15,.35,.48,.07,1.33,'34454a')
    for j in range(5):
        slab(side*.34,-.15,2.15+.11*j,.46,.06,.055,'203138')
save('shutter')

for i in range(5):
    slab(0,0,i*.26,1.64,.16,.25,'526568')
    slab(0,-.09,i*.26+.21,1.68,.07,.045,'8d9b99')
for x in [-.78,.78]:
    slab(x,-.11,0,.08,.11,1.32,'29383e')
save('guard')

# The northern half of the rotunda: long curved ribs and horizontal glazing hoops.
def dome(angle, t):
    r = 19*cos(t)
    return (r*sin(angle),r*cos(angle),8.3+12.5*sin(t))


for j in range(-20,21):
    a = pi*j/40
    path = [dome(a,i*pi/36) for i in range(18)]
    for u,v in zip(path,path[1:]):
        beam(u,v,.108 if j%4==0 else .031,'788686',n=5)
    if j%4==0:
        beam((path[0][0],path[0][1],0),path[0],.14,'88918b')
for i in [0,1,4,7,10,13,16]:
    path = [dome(pi*j/80,i*pi/36) for j in range(-40,41)]
    for u,v in zip(path,path[1:]):
        beam(u,v,.054,'859493',n=5)
save('conservatory_dome')

# Poppy, built in local coordinates for the short plinth.
beam((0,0,0),(.06,0,.28),.014,'45513a')
beam((.06,0,.28),(-.02,0,.66),.013,'45513a',.009)
for i in [-1,1]:
    oval((i*.085,0,.27-i*.06),(.14,.028,.047),'606845',8,.1,i*.56)
for i in range(7):
    a = i*tau/7
    oval((-.02+.14*cos(a),-.025*i/7,.68+.14*sin(a)),(.155,.064,.124),
         'fa2314' if i%2 else 'd91810',10,.18,a)
oval((-.02,-.085,.68),(.084,.05,.078),'391514',8,.12)
for i in range(9):
    a = i*tau/9
    oval((-.02+.066*cos(a),-.13,.68+.063*sin(a)),(.012,.012,.012),'f19323',5)
save('poppy')


# Articulated pieces, separate local pivots. Godot animates the imported part nodes.
pieces = []
def joint(name, parent, xyz):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    keys = list(dict.fromkeys(colors))
    for key in keys:
        mesh.materials.append(paint(key))
    for f, key in zip(mesh.polygons,colors):
        f.material_index = keys.index(key)
        f.use_smooth = True
    obj = bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent = parent
    obj.location = xyz
    pieces.append(obj)
    verts.clear()
    faces.clear()
    colors.clear()
    return obj

coat, boot, hair, skin = '30323b','191b21','15151a','d6986d'
beam((0,0,-.14),(0,0,.47),.285,coat,.161,16)
beam((0,0,.44),(0,0,.53),.18,'44434a',.14,16)
beam((0,0,-.15),(0,0,-.12),.288,'24232c',.286,16)
body = joint('Coat',None,(0,0,.69))
oval((.045,0,.14),(.243,.231,.25),skin,18)
oval((-.05,0,.2),(.277,.267,.278),hair,20)
oval((.276,0,.117),(.033,.046,.027),skin)
for side in [-1,1]:
    oval((.227,.134*side,.136),(.019,.019,.033),'231d22')
    for k in range(7):
        a = k*.34
        x,y = -.038-.196*cos(a),side*.201*sin(a)
        beam((x-.025,y,.0),(x+.012,y,.298),.097,hair,.075,10)
    for k in range(5):
        oval((.201-.01*k,.037*k*side,.282),(.087,.077,.099),hair,10,.02,-.25)
joint('Head',body,(0,0,.46))
for side, suffix in [(-1,'Near'),(1,'Far')]:
    beam((0,0,0),(0,0,-.292),.075,'393740',.054)
    thigh = joint('Thigh'+suffix,body,(0,.098*side,-.067))
    beam((0,0,0),(0,0,-.239),.056,'292733',.046)
    beam((0,0,-.143),(0,0,-.289),.076,boot,.067)
    oval((.048,0,-.275),(.135,.071,.057),boot)
    joint('Shin'+suffix,thigh,(0,0,-.29))
    beam((0,0,0),(0,0,-.24),.08,coat,.068)
    oval((0,0,0),(.08,.075,.077),coat)
    arm = joint('Arm'+suffix,body,(0,.158*side,.37))
    beam((0,0,.019),(0,0,-.18),.068,coat,.071)
    oval((0,0,-.217),(.046,.043,.074),skin)
    joint('Hand'+suffix,arm,(0,0,-.23))
bpy.ops.object.select_all(action='DESELECT')
for obj in pieces:
    obj.select_set(True)
bpy.ops.export_scene.gltf(filepath=str(out/'child.glb'), use_selection=True,
                          export_format='GLB',export_animations=False)
