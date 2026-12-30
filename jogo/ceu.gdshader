shader_type sky;
uniform sampler2D ruido: repeat_enable,filter_linear_mipmap;
uniform vec3 sol=vec3(.3,.3,-.9);
uniform float dia=1.;
uniform float chuva=0.;
void sky() {
	vec3 dir = normalize(EYEDIR);
	float h = max(dir.y,0.);
	float d = max(dot(dir,sol),0.);
	float alto = smoothstep(0.0,.64,h);
	vec3 horizonte = mix(vec3(.94,.67,.46),vec3(.96,.856,.729),smoothstep(.0,.44,sol.y));
	vec3 fundo = mix(horizonte, vec3(.18,.407,.604),pow(alto,.38));
	vec2 uv=dir.xz/(h+.065)*.14+vec2(.0013*TIME,0.);
	float n= texture(ruido,uv).r*.68+texture(ruido,uv*2.6).r*.23+texture(ruido,uv*6.).r*.09;
	float clouds=smoothstep(.516,.71,n+chuva*.25)*smoothstep(.014,.2,h);
	vec3 nuvem=mix(vec3(1.0,.94,.81),vec3(.58,.617,.67),smoothstep(.68,.97,n));
	vec3 sky=mix(fundo,nuvem,clouds*.9);
	sky+=vec3(1.,.74,.44)*(pow(d,6.)*.21+pow(d,110.)*.48+smoothstep(.99977,.99987,d));
	sky=mix(sky,vec3(.36,.41,.46)+.18*n,chuva*.79);
	float estrelas=step(.9985,fract(sin(dot(floor(dir.xy*620.),vec2(74.441,135.37)))*4132.55))*smoothstep(.1,.3,h);
	COLOR=mix(vec3(.021,.043,.095)+vec3(.06,.065,.08)*(1.-alto)+.47*estrelas,sky,dia);
}
