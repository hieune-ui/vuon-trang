"""Run with Blender --background --python tools/kit.py from project root."""
import bpy, random
from pathlib import Path
from mathutils import Vector
random.seed(41)
def start():
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.delete()
def beam(a,b,r):
    d=Vector(b)-Vector(a)
    bpy.ops.mesh.primitive_cone_add(vertices=8,radius1=r,radius2=r*.76,depth=d.length,location=Vector(a)+d*.5)
    bpy.context.object.rotation_euler=d.to_track_quat('Z','Y').to_euler()
def save(name):
    bpy.ops.object.select_all(action='SELECT')
    bpy.ops.object.join()
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    bpy.ops.export_scene.gltf(filepath=str(Path.cwd()/'assets'/'models'/(name+'.glb')),export_format='GLB')
start()
beam((0,0,0),(0,0,3),.18)
for x,y,h in [(-1,0,3.5),(1,0,3.6),(0,.35,4.2),(0,-.6,3.7)]:
    beam((0,0,2),(x,y,h),.11)
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=2,location=(x,y,h))
    bpy.context.object.scale=(1.65,1.4,.74)
    for v in bpy.context.object.data.vertices:
        v.co*=random.uniform(.92,1.08)
save('orchard_tree')
start()
for s in [-1,1]:
    beam((s*4,0,0),(s*4,0,8),.22)
    beam((s*4,0,8),(s*3,0,10),.17)
    beam((s*3,0,10),(0,0,12),.16)
    beam((s*4,0,6),(s*2,0,8),.09)
beam((-4,0,8),(4,0,8),.1)
save('glass_rib')
