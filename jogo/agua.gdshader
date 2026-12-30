shader_type spatial;
uniform sampler2D ruido:repeat_enable,filter_linear_mipmap;
uniform float dia=1.;
void fragment(){
	vec2 a=UV*vec2(23.,4.);
	float r=texture(ruido,a+vec2(TIME*.064,0.)).r;
	float s=texture(ruido,a*1.76-vec2(TIME*.07,TIME*.024)).r;
	ALBEDO=mix(vec3(.048,.163,.145),vec3(.46,.61,.65),r*s);
	EMISSION=vec3(.214,.289,.3)*dia*(1.-dot(VIEW,NORMAL))*r+.436*dia*smoothstep(1.59,1.84,r+s);
	ROUGHNESS=.19;
}
