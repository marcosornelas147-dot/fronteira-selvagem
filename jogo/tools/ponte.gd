# Gera dados binários dos modelos originais para leitura em Unity URP.
extends SceneTree
var out
var n=0
var ids={}
var game
func _initialize(): call_deferred("run")
func run():
	game=load("res://Vale.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.hero.name="Nilo"
	for pair in [[game.rides,"Montaria"],[game.guns,"Arma"]]:
		for i in pair[0].size(): pair[0][i].name=pair[1]+str(i)
	for pair in [[game.people,"Morador"],[game.beasts,"Cervo"],[game.cops,"Lei"]]:
		for i in pair[0].size(): pair[0][i].body.name=pair[1]+str(i)
	game.guard.body.name="Vigia"
	game.escort.name="Guia"
	var path="res://UnityURP/Assets/Resources/"
	out=FileAccess.open(path+"vale.bytes",FileAccess.WRITE)
	assert(out!=null)
	out.store_32(0)
	for obj in game.get_children(): tree(obj,-1)
	out.seek(0)
	out.store_32(n)
	out.close()
	print("URP_NODES ",n," MESHES ",ids.size())
	quit()
func vec(p):
	out.store_float(p.x)
	out.store_float(p.y)
	out.store_float(-p.z)
func tree(obj,parent):
	if not obj is Node3D or obj is Light3D or obj is Camera3D: return
	var mesh=null
	var mat=null
	if obj is MeshInstance3D:
		mesh=obj.mesh
		mat=obj.get_active_material(0)
		if mesh is PlaneMesh and mesh.size.x<100: return
	elif obj is MultiMeshInstance3D:
		var st=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for j in obj.multimesh.instance_count: st.append_from(obj.multimesh.mesh,0,obj.multimesh.get_instance_transform(j))
		mesh=st.commit()
		mat=obj.multimesh.mesh.material
	var index=n
	n+=1
	out.store_32(parent)
	out.store_pascal_string(str(obj.name))
	out.store_8(1 if obj.visible else 0)
	vec(obj.position)
	var q=obj.quaternion
	for value in [-q.x,-q.y,q.z,q.w,obj.scale.x,obj.scale.y,obj.scale.z]: out.store_float(value)
	out.store_pascal_string(obj.text if obj is Label3D else "")
	if not mesh: out.store_32(-1)
	else:
		var key=mesh.get_instance_id()
		var fresh=not ids.has(key)
		if fresh: ids[key]=ids.size()
		out.store_32(ids[key])
		if fresh:
			var arrays=mesh.surface_get_arrays(0)
			var v=arrays[Mesh.ARRAY_VERTEX]
			var norm=arrays[Mesh.ARRAY_NORMAL]
			var uv=arrays[Mesh.ARRAY_TEX_UV]
			var ix=arrays[Mesh.ARRAY_INDEX]
			out.store_32(v.size())
			for k in v.size():
				vec(v[k])
				vec(norm[k] if norm else Vector3.UP)
				var u=uv[k] if uv else Vector2.ZERO
				if mat is ShaderMaterial: u*=94
				out.store_float(u.x)
				out.store_float(1.-u.y)
			if not ix: ix=range(v.size())
			out.store_32(ix.size())
			out.store_buffer(PackedInt32Array(ix).to_byte_array())
		var tex=""
		var c=Color.WHITE
		if mat is StandardMaterial3D:
			c=mat.albedo_color
			if mat.albedo_texture: tex=mat.albedo_texture.resource_path.get_file().get_basename()
		elif mat==game.w.water: c=Color("478084")
		else: tex="terra"
		out.store_pascal_string(tex)
		out.store_pascal_string(c.to_html(false))
	for node in obj.get_children(): tree(node,index)
