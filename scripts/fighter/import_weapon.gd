@tool
extends EditorScenePostImport

# These two FBXs contain both hands in a single surface. Separate them at
# import time so each side can follow a different bone without runtime slicing.
func _post_import(scene:Node)->Object:
	var asset=get_source_file().get_file().get_basename()
	if asset not in ["angampora_hands","twin_kinissa"]: return scene
	var source=scene.find_child("model",true,false) as MeshInstance3D
	var arrays=source.mesh.surface_get_arrays(0)
	var points:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
	var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
	var axis=0 if asset=="angampora_hands" else 1
	for side in 2:
		var selected=PackedInt32Array()
		for j in range(0,indices.size(),3):
			if int(points[indices[j]][axis]>0)==side:
				selected.append(indices[j])
				selected.append(indices[j+1])
				selected.append(indices[j+2])
		var mesh=ArrayMesh.new()
		arrays[Mesh.ARRAY_INDEX]=selected
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var part=MeshInstance3D.new()
		part.name="Grip"+str(side)
		part.mesh=mesh
		part.transform=source.transform
		scene.add_child(part)
		part.owner=scene
	source.free()
	return scene
