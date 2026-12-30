shader_type spatial;
uniform sampler2D terra:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D relevo:hint_normal,repeat_enable,filter_linear_mipmap;
uniform sampler2D ruido:repeat_enable,filter_linear_mipmap;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
	vec2 uv=pos.xz;
	float n=texture(ruido,uv*.021).r;
	float estrada=abs(uv.x+sin(uv.y*.19)*.37+sin(max(-uv.y-26.,0.)*.083)*5.);
	float largura=3.+2.*(1.-smoothstep(28.,47.,abs(uv.y)));
	float lado=smoothstep(largura-.8,largura+1.5,estrada+(n-.5)*3.);
	float marca=smoothstep(.068,.195,abs(estrada-1.52+n*.065));
	vec3 chao=texture(terra,uv*.34).rgb*.68+texture(terra,uv*.091).rgb*.32;
	vec3 campo=mix(vec3(.62,.61,.42),vec3(.233,.344,.184),smoothstep(.37,.85,n)*smoothstep(27.,53.,length(uv)));
	ALBEDO=.83*chao*mix(vec3(.84+.16*marca),campo,lado)*(.759+.47*n);
	NORMAL_MAP=texture(relevo,uv*.34).rgb;
	NORMAL_MAP_DEPTH=.68;
	ROUGHNESS=.97;
}
