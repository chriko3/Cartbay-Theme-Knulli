// Cartbay: puts the scraped picture on the label
// All layout maths runs per corner (vertex part), so the pixel part stays cheap: 60 fps on the RG35XX SP.
// The frontend hands over pictures upside down (v=1 is the top); the image is 4x the window, clipped by its container.
#if defined(VERTEX)
uniform mat4 MVPMatrix;
attribute vec2 VertexCoord;
attribute vec2 TexCoord;
attribute vec4 COLOR;
uniform vec2 textureSize;
uniform vec2 outputSize;
uniform float uAsp;
uniform float uKind;
uniform float uDisc;
varying vec4 v_col;
varying vec2 v_w;    // window coordinates, top left = 0
varying vec2 v_flat; // picture coordinates for flat pictures
varying vec2 v_alt;  // the same without the black Dreamcast strip
varying vec3 v_box;  // homogeneous coordinates on the front of a 3D box
varying vec3 v_box2; // the same without the red Genesis strip
varying vec4 v_step; // size of a quarter screen pixel in the picture: flat xy, box zw
varying vec3 v_opt;  // has a box shape, special case, disc edge
bool is(float k){return abs(uKind-k)<.5;}
vec2 fit(float A,float a,vec2 w,out vec2 s){ // cover the window
  vec2 o=vec2(0.0);s=vec2(1.0);
  if(A<uAsp){float k=A/uAsp;s.y=k;o.y=(1.0-k)*(is(11.0)?.55:uDisc>.5?.42:is(1.0)?.80:is(12.0)?.5:k<.62?.12:0.0);}
  else{s.x=uAsp/A;o.x=(1.0-s.x)*(is(10.0)&&a>1.0?.12:.5);}
  return o+w*s;
}
// c: strips to drop (left, right, top, bottom); 1.5% margin hides scan borders
vec2 place(float A,vec4 c,vec2 w,out vec2 s){
  c=max(c,vec4(.015));vec2 k=vec2(1.0-c.x-c.y,1.0-c.z-c.w);
  vec2 p=fit(A*k.x/k.y,A,w,s);s*=k;return c.xz+p*k;
}
void main(){
  gl_Position=MVPMatrix*vec4(VertexCoord.xy,0.0,1.0);v_col=COLOR;
  vec2 w=vec2(TexCoord.x-.5,.5-TexCoord.y)*4.0+.5,s;v_w=w;
  vec2 px=1.0/max(abs(outputSize)*.25*1.65,vec2(1.0));
  float ta=textureSize.x/textureSize.y,a=0.0;
  mat3 H=mat3(1.0);vec4 cb=vec4(0.0),cf=vec4(0.0),ca=vec4(0.0);float m=0.0;
  if(!is(9.0)){
    if(abs(ta-0.54167)<.0065 && is(15.)){H=mat3(1.00794,0.14116,0.28348,0.00000,0.95833,0.00000,0.24000,0.01500,1.00000);a=0.72000;cb=vec4(0.00000,0.00000,0.00000,0.00000);}
    else if(abs(ta-0.54167)<.0065){H=mat3(1.00794,0.14116,0.28348,0.00000,0.95833,0.00000,0.24000,0.01500,1.00000);a=0.72000;cb=vec4(0.00000,0.00000,0.00000,0.00000);}
    else if(abs(ta-0.74667)<.0065 && is(3.)){H=mat3(1.03093,0.13570,0.26773,-0.00000,0.92333,-0.00000,0.18304,0.03333,1.00000);a=1.00000;cb=vec4(0.14500,0.00000,0.00000,0.00000);}
    else if(abs(ta-0.74667)<.0065){H=mat3(1.03093,0.13570,0.26773,-0.00000,0.92333,-0.00000,0.18304,0.03333,1.00000);a=1.00000;cb=vec4(0.18500,0.00000,0.00000,0.00000);}
    else if(abs(ta-0.79000)<.0065 && is(7.)){H=mat3(1.10280,0.14580,0.28637,0.00000,0.92833,0.00000,0.12658,0.03000,1.00000);a=1.12000;cb=vec4(0.07000,0.00000,0.00000,0.17500);}
    else if(abs(ta-0.78594)<.0065 && is(5.)){H=mat3(1.06179,0.15048,0.29892,0.00000,0.94375,0.00000,0.18290,0.02813,1.00000);a=1.11000;cb=vec4(0.21500,0.00000,0.00000,0.00000);}
    else if(abs(ta-0.77187)<.0065 && is(2.)){H=mat3(1.10176,0.14062,0.28390,0.00000,0.94688,0.00000,0.14575,0.02187,1.00000);a=1.00000;cb=vec4(0.00000,0.00000,0.00000,0.00000);}
    else if(abs(ta-0.77187)<.0065){H=mat3(1.10176,0.14062,0.28390,0.00000,0.94688,0.00000,0.14575,0.02187,1.00000);a=1.00000;cb=vec4(0.21500,0.00000,0.00000,0.00000);}
    else if(abs(ta-1.84615)<.0065 && is(4.)){H=mat3(0.76000,0.00000,0.00000,-0.10959,0.55718,-0.21918,0.12000,0.03385,1.00000);a=1.40000;cb=vec4(0.00000,0.19000,0.00000,0.00000);}
    else if(abs(ta-1.84615)<.0065){H=mat3(0.76000,0.00000,0.00000,-0.10959,0.55718,-0.21918,0.12000,0.03385,1.00000);a=1.40000;cb=vec4(0.00000,0.00000,0.00000,0.00000);}
    else if(abs(ta-0.52500)<.0065){H=mat3(0.95381,0.11646,0.22921,0.00000,0.91167,0.00000,0.22857,0.04333,1.00000);a=0.62000;cb=vec4(0.17500,0.00000,0.00000,0.00000);}
    else if(abs(ta-1.34188)<.0065){H=mat3(0.57457,-0.24682,0.34116,0.37106,0.26490,-0.35770,0.01486,0.26211,1.00000);a=0.85000;cb=vec4(0.00000,0.00000,0.00000,0.00000);}
    else if(abs(ta-0.44500)<.0065){H=mat3(1.05965,0.12008,0.24390,-0.00000,0.93500,-0.00000,0.14232,0.03333,1.00000);a=0.58000;cb=vec4(0.00000,0.00000,0.00000,0.00000);}
  }
  // flat covers
  if((is(1.0)||is(16.0)||is(6.0)||is(14.0)) && ta>.9 && ta<1.1) cf.x=is(1.0)||is(16.0)?.225:.205;
  if((is(1.0)||is(16.0)) && ta>=1.1 && ta<1.4){m=4.0;ca.x=.225*1.02/ta;}
  if(is(5.0) && ta>.9 && ta<1.25) cf.x=.165;
  if(is(7.0) && ta>1.10 && ta<1.25) cf.x=.235;
  if(is(7.0) && ta>.9 && ta<=1.10){m=5.0;ca.w=.175;}
  if(is(8.0) && ta<.67) cf.x=.175;
  if(is(4.0) && ta>1.25 && ta<1.55) cf.y=.19;
  if(is(3.0) && ta>.9 && ta<1.1){m=2.0;ca.x=.145;}
  if(is(15.0) && ta<.85){m=3.0;ca.x=.225;}
  v_opt=vec3(a>0.0?1.0:0.0,m,px.x);
  v_box=v_box2=vec3(0.0,0.0,1.0);v_step=vec4(0.0);
  if(a>0.0){v_box=H*vec3(place(a,cb,w,s),1.0);v_step.zw=s*px*.27*vec2(.6,.8);if(m==3.0)v_box2=H*vec3(place(a,ca,w,s),1.0);}
  vec2 p;
  if(is(9.0)){s=ta>uAsp?vec2(1.0,ta/uAsp):vec2(uAsp/ta,1.0);p=(w-.5)*s+.5;}
  else if(is(13.0) && ta>1.0 && ta<uAsp*.97){s=vec2(uAsp/ta,1.0);p=(w-.5)*s+.5;v_opt.y=1.0;}
  else p=place(ta,cf,w,s);
  v_flat=p;v_step.xy=s*px*.27;
  v_alt=m>1.5?place(ta,ca,w,s):p;
}
#elif defined(FRAGMENT)
#ifdef GL_ES
precision highp float;
#endif
varying vec4 v_col;
varying vec2 v_w;
varying vec2 v_flat;
varying vec2 v_alt;
varying vec3 v_box;
varying vec3 v_box2;
varying vec4 v_step;
varying vec3 v_opt;
uniform sampler2D u_tex;
uniform float uAsp;
uniform float uKind;
uniform float uDisc;
uniform vec2 textureSize;
vec3 at(vec2 p,vec3 bg){vec4 t=texture2D(u_tex,vec2(p.x,1.0-p.y));return mix(bg,t.rgb,t.a);}
vec3 T(float x,float y){return texture2D(u_tex,vec2(x,1.0-y)).rgb;}
bool red(vec3 c){return c.r>.4&&c.g<.28&&c.b<.3&&c.r>2.2*max(c.g,c.b);}
void main(){
  float al=1.0;
  if(uDisc>.5){float r=length(v_w-.5);if(r>.5||r<.075)discard;al=1.0-smoothstep(.5-1.5*v_opt.z,.5,r);}
  bool shot=uKind>8.5&&uKind<9.5,box=v_opt.x>.5&&texture2D(u_tex,vec2(.006,.994)).a<.5;
  vec3 bg=shot?vec3(.98,.976,.96):vec3(.102,.11,.149),c;
  vec2 p=v_flat,d=v_step.xy;
  float m=v_opt.y;
  if(box){
    vec3 b=v_box;
    if(m>2.5&&m<3.5&&red((T(.27,.35)+T(.27,.5)+T(.27,.65))/3.0))b=v_box2; // red Genesis strip
    p=b.xy/b.z;d=v_step.zw;
  }
  else if(m>1.5){ // is a printed strip there at all?
    bool cut;
    if(m<2.5)cut=dot(T(.012,.2)+T(.012,.4)+T(.012,.6)+T(.012,.8),vec3(.34))<.5;          // black, Dreamcast
    else if(m<3.5)cut=red((T(.04,.35)+T(.04,.5)+T(.04,.65))/3.0);                        // red, Genesis
    else if(m<4.5){vec3 q=(T(.02,.3)+T(.02,.5)+T(.02,.7))/3.0;cut=max(q.r,max(q.g,q.b))-min(q.r,min(q.g,q.b))<.1&&q.g>.4;} // silver, GBA
    else cut=dot(T(.05,.87)+T(.05,.97)+T(.96,.87)+T(.96,.97),vec3(.34))<.5;              // black foot, PlayStation PAL
    if(cut)p=v_alt;
  }
  if(shot&&(p.x<0.0||p.y<0.0||p.x>1.0||p.y>1.0))c=bg;
  else if(!box&&v_opt.y>.5&&v_opt.y<1.5&&(p.x<0.0||p.x>1.0)){ // soft sides
    vec2 q=vec2(v_w.x,.5+(v_w.y-.5)*textureSize.x/textureSize.y/uAsp);c=vec3(0.0);
    for(int i=0;i<4;i++)for(int j=0;j<4;j++){vec2 e=clamp(q+(vec2(float(i),float(j))-1.5)*vec2(.034,.046),.01,.99);c+=texture2D(u_tex,vec2(e.x,1.0-e.y)).rgb;}
    c*=.0375;
  } else {
    p=clamp(p,.003,.997);
    c=(at(p+vec2(d.x,d.y*.4),bg)+at(p+vec2(-d.x*.4,d.y),bg)+at(p+vec2(-d.x,-d.y*.4),bg)+at(p+vec2(d.x*.4,-d.y),bg))*.25;
  }
  if(uKind>.5&&uKind<1.5)c*=.42; // GBA: dimmed, so the game's logo on top stands out
  gl_FragColor=vec4(c,al)*v_col;
}
#endif
