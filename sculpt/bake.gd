extends SceneTree
func _initialize():
 for fn in DirAccess.get_files_at("res://sculpt"):
  if fn.ends_with(".raw"):
   var f=FileAccess.open("res://sculpt/"+fn,FileAccess.READ)
   var n=f.get_32()
   var m=f.get_32()
   var a=[]
   a.resize(Mesh.ARRAY_MAX)
   a[Mesh.ARRAY_VERTEX]=f.get_buffer(n*12).to_vector3_array()
   a[Mesh.ARRAY_NORMAL]=f.get_buffer(n*12).to_vector3_array()
   a[Mesh.ARRAY_INDEX]=f.get_buffer(m*4).to_int32_array()
   var mesh=ArrayMesh.new()
   mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,a)
   print(fn," ",n," ",ResourceSaver.save(mesh,"res://meshes/"+fn.get_basename()+".res",ResourceSaver.FLAG_COMPRESS))
 quit()
