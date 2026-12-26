// Jeszcze dolecę! • Rysunek postaci, bez tła i ekwipunku.
// Numer pozy w Godocie jest indeksem tablicy KLATKI, a jej wartość
// oznacza moment w oryginalnym cyklu animacji.
const fs = require('node:fs');
const path = require('node:path');
const { createCanvas, Path2D } = require('@napi-rs/canvas');
const KLATKI = [0, 32, 35, 38, 41, 71, 82, 89, 102, 105, 116, 132, 7, 17, 27, 120, 143, 150];
const W = 1920, H = 1440, pi = Math.PI;
const {sin, cos, hypot, atan2, abs, min, max, sqrt} = Math;
const art = createCanvas(W, H), ac = art.getContext('2d');

// Interpolacja ruchu między pozami.
const cap=(a,b=0,c=1)=>max(b,min(c,a)), mix=(a,b,x)=>a+(b-a)*x, ease=t=>t*t*(3-2*t), step=(a,b,t)=>ease(cap((t-a)/(b-a))), rad=t=>pi*t/180, wave=(t,p)=>sin(2*pi*t/p);
function val(t,keys){
 if(t<=keys[0][0])return keys[0].slice(1);
 if(t>=keys.at(-1)[0])return keys.at(-1).slice(1);
 let i=1;while(t>keys[i][0])i++;
 let a=keys[i-1],b=keys[i],l=keys[i-2]||a,r=keys[i+1]||b,h=b[0]-a[0],x=(t-a[0])/h;
 return a.slice(1).map((u,j)=>{j++;let v=b[j],d=v-u,
 m0=(u-l[j])*d<=0?0:Math.sign(d)*min(abs(2*d),abs((v-l[j])*h/(b[0]-l[0]))),
 m1=(r[j]-v)*d<=0?0:Math.sign(d)*min(abs(2*d),abs((r[j]-u)*h/(r[0]-a[0])));
 return mix(u,v,ease(x))+x*(1-x)*((1-x)*m0-x*m1)});
}
const k=(t,...keys)=>val(t,keys)[0], rot=(x,y,a)=>[x*cos(a)-y*sin(a),x*sin(a)+y*cos(a)];
let c=ac;
const ink='#120e0c', snow='#fffdf4',orange='#ffb107',scarlet='#fa2523',darkred='#d92019';
function local(x=0,y=0,a=0,s=1,z=s){c.save();c.translate(x,y);c.rotate(a);c.scale(s,z)}
const end=()=>c.restore()
function shape(d,f=ink,b=null,w=8){
 let p=typeof d=='string'?new Path2D(d):d;
 if(f){c.fillStyle=f;c.fill(p)}
 if(b){c.lineWidth=w;c.strokeStyle=b;c.stroke(p)}
}
const line=(d,w=8,col=ink)=>shape(d,null,col,w), cartoon=(d,f=snow,w=9)=>shape(d,f,ink,w);
function el(x,y,a,b,f,s=null,w=7,r=0){let p=new Path2D();p.ellipse(x,y,a,b,r,0,2*pi);shape(p,f,s,w)}
function seed(x){let z=sin(x*157.13+7.82)*24657;return z-Math.floor(z)}
function inkTick(x1,y1,x2,y2,weight,color=ink){let a=atan2(y2-y1,x2-x1);local(x1,y1,a);let len=hypot(y2-y1,x2-x1);shape(`M0 0 Q${len*.84} ${-weight} ${len} 0 Q${len*.65} ${weight*.82} 0 0`,color);end()}
// Trzy pasma grzebienia falują niezależnie od nasady po końce.
function plume(t,i,winds,angle,v,shock,speed){
 let L=[480,678,497][i], R=[48,42,46][i], y0=[-73,-57,-36][i], x0=[20,2,-23][i], dy=[-143,-15,89][i], 
 aa=[32,33,24][i], phase=[.1,.38,-.3][i], samples=[];
 let a=-angle*(.87+.05*i)+rad(k(t,[0,0],[16,-8],[27,6],[38,0],[59,3],[74,17],[84,3],[103,0],[111,12],[118,46],[121,71],[125,-7],[131,-4],[138,8],[154,-9],[164,17],[168,-9],[174,3],[180,0]));
 local(x0,y0,a);
 for(let j=0;j<=32;j++){
  const u=j/32, p=sin(pi*u),m=1-0.18*shock,
   x=-L*u*(1-.18*shock+.02*winds),
   y=(dy*u+(i===0?-38:i===1?10:21)*p+aa*sin(2*pi*u+phase)*(1-.32*winds)
   +u*(sin(t*pi/10-4.1*u+i*.35)*10+sin(t*.85-6.4*u+i*.63)*speed*27+v*u*.76)) * m
   +shock*(59*p-50*u*u)*(i==1?1.9:1);
  samples.push([x,y,R*(.66+.32*step(.01,.47,u)+.13*sin(3*pi*u)+.05*u)]);
 }
 let p=new Path2D(),right=[];
 for(let j=0;j<samples.length;j++){let [x,y,r]=samples[j],s=samples[max(0,j-1)],e=samples[min(32,j+1)],z=atan2(e[1]-s[1],e[0]-s[0])-pi/2;
 let dx=r*cos(z),dy=r*sin(z);
 if(!j)p.moveTo(x+dx,y+dy);else p.lineTo(x+dx,y+dy);right.push([x-dx,y-dy]);
 if(j===32)p.arc(x,y,r,z,z+pi)}
 for(let j=32;j>=0;j--)p.lineTo(...right[j]);p.arc(0,0,samples[0][2],-.5*pi,.5*pi);p.closePath();cartoon(p,scarlet,8.5);end()
}
function eye(t,far,open,gx,gy,pupil,panic){
 local(far?109:0,far?-31:0,far?-.36:-.18,far?.83:1);
 let w=78+panic*3,h=81+panic*6;
 if(open<.099){
  el(0,0,w,h*.88,snow,ink,8.7);
  line('M-65 4 Q-1 48 67 -8',12);
  if(panic>.1){line('M-61 -17 L-8 14 L-55 44',8)}
 }else{
   el(0,0,w,h,snow,ink,8.7);
   c.save();let p=new Path2D();p.ellipse(0,0,w,h,0,0,2*pi);c.clip(p);
   let [px,py]=rot(gx*61,gy*61,far?.36:.18);let ratio=max(1,hypot(px,py)/62);px/=ratio;py/=ratio;
   el(px,py,8.7*pupil,15.1*pupil,ink,null,0,-.17);
   if(open<.996){let top= -h*open+(1-open)*29,bottom=h*open+(1-open)*29;
    cartoon(`M-94 -116 L97 -116 L94 ${top-21} Q0 ${top+21} -95 ${top-9}Z`,snow,7);
    cartoon(`M-100 117 L98 117 L99 ${bottom-21} Q0 ${bottom+18} -96 ${bottom-12}Z`,snow,7);
   }
   end();
 }
 end()
}
function face(t,z){
 let {hX,hY,ha,vel,shock,run}=z;
 let blink=k(t,[0,1],[5,1],[7,0],[8,0],[10,1],[17,.71],[26,.64],[30,.92],[41,1],[59,.82],[64,.55],[68,1],[81,1],[84,0],[87,0],[89,1],[117,1],[119,0],[126,0],[130,.52],[137,.4],[141,.46],[145,1],[152,1],[154,.03],[157,1],[165,1],[168,.02],[171,1],[180,1]);
 let [gx,gy,pupil]=val(t,[[0,1,-.07,1],[8,1,-.07,1],[11,.53,-.77,1],[18,.53,-.72,1],[20,1,-.13,1],[57,1,0,1],[67,.91,-.45,1],[80,1,-.02,1],[90,1,-.05,1],[93,.54,.79,.9],[95,.54,.79,.9],[97,-.02,.92,.78],[116,.22,.85,.82],[121,1,.05,1],[130,.14,.67,1],[139,-.44,.41,1],[145,-.6,-.33,1],[154,-.6,-.33,1],[157,.9,.03,1],[171,1,-.07,1],[180,1,-.07,1]]);
 let panic=k(t,[0,0],[90,0],[96,1],[122,1],[125,0],[180,0]);
 let mouth=k(t,[0,0],[13,0],[17,.095],[24,0],[39,.04],[57,.12],[64,0],[77,0],[86,.05],[92,0],[97,.2],[101,.93],[109,1],[117,.92],[119,0],[148,0],[152,.1],[158,0],[180,0]);
 let smile=k(t,[0,1],[15,1.3],[27,.35],[42,.86],[74,1.18],[88,1.26],[94,-.32],[119,0],[130,-.48],[142,-.42],[147,.1],[152,1.5],[169,1],[180,1]);
 let winds=step(23,39,t)-step(111,126,t), wobble=sin(t*.99)*run;
 local(hX,hY,ha,1+shock*.09,1-shock*.13);
 // Dzwonek porusza się razem z dolną częścią dzioba.
 local(4,135+mouth*48,rad(k(t,[0,7],[15,19],[24,-3],[31,51],[47,50],[66,67],[78,64],[91,35],[103,9],[116,45],[119,104],[124,97],[129,98],[142,95],[145,81],[150,32],[159,-21],[164,24],[169,-4],[176,7],[180,7])+wobble*14)-ha*.55);
 cartoon('M-16 -23C-9 5 -64 94 -57 123C-50 167 15 153 17 105 Q22 77 19 9Z',scarlet,8.6);end();
 for(let i=0;i<3;i++)plume(t,i,winds,ha,vel,shock,run+panic*.65);
 // Położenie oczu wyznacza kontur głowy i dziób.
 shape('M-56 52 Q-111 58 -123 91 Q-137 115 -62 154 L-4 126 L20 21Z',snow);
 line('M-41 44 Q-109 52 -126 89 Q-138 108 -98 132 M-63 153 L-27 153',8.4)
 let m=mouth, lift=20*smile;
 let [tx,ty]=rot(210,-5,.74*m);tx-=78;ty+=95;
 let lw=ty+34-22*m;
 cartoon(`M-75 80 Q36 77 190 64 Q${tx-11} ${ty-36} ${tx} ${ty} Q-69 ${lw+76} -82 108Z`,orange,8.3);
 if(m>.01){
  shape(`M-75 83 Q53 64 178 80 L${tx-8} ${ty-2} Q-41 ${lw+34} -75 103Z`,'#421e25',ink,6);
  if(m>.36)shape(`M-60 117 Q-45 ${ty-37} ${tx-19} ${ty-4} Q${tx-53} ${ty-66} -60 117Z`,'#ff7462')
 }
 let cy=96-lift*.52;
 shape(`M-92 111 Q-110 60 -34 51 L43 1 L96 -21 L103 60 C215 -45 331 2 303 92 C219 42 122 149 14 ${136+lift*.19} Q-39 ${130+lift*.12} -76 ${cy} Q-84 99 -92 111 Z`,orange);
 line(`M103 60 C215 -45 331 2 303 92 C219 42 122 149 14 ${136+lift*.19} Q-39 ${130+lift*.12} -76 ${cy}`,9);
 shape(`M-83 ${cy+27} Q-98 ${cy-2} -73 ${cy-12} Q-56 ${cy-17} -51 ${cy-2} Q-76 ${cy-13} -83 ${cy+27}`);
 shape('M75 64 Q79 41 93 58 Q85 53 75 64')
 eye(t,1,blink,gx,gy,pupil,panic);eye(t,0,blink,gx,gy,pupil,panic);
 end()
}
// Przesunięcia przy kontakcie z ziemią zapobiegają ślizganiu się łap.
function pose(t){
 let [cx,high,lean,hX,hY,ang,wide,tall,zoom]=val(t,[
 // Czas, biodro, wysokość, pochylenie, oczy (x, y), kąt głowy, skala tułowia (x, y), zbliżenie.
 [0,690,520,0,449,-386,0,1,1,.91],
 [7,690,509,1,448,-362,2,1.02,.98,.91],
 [15,690,574,-10,334,-505,-16,.98,1.05,.91],
 [19,679,555,-9,334,-476,-12,.99,1.04,.91],
 [26,577,296,7,497,-221,-7,1.11,.83,.94],
 [28,573,285,8,521,-210,-7,1.1,.85,.94],
 [31,623,479,4,563,-267,0,1.07,.91,.89],
 [37,649,505,-1,567,-286,2,1,1,.82],
 [53,653,501,0,565,-281,4,1,1,.82],
 [59,644,487,1,564,-271,2,1.02,1,.82],
 [63,651,336,12,565,-174,-6,1.12,.8,.82],
 [65,659,320,8,538,-210,-13,1.12,.82,.82],
 [68,767,635,-21,433,-395,-25,.96,1.14,.79],
 [73,853,852,-23,445,-351,-19,1.03,1,.78],
 [79,895,909,-9,536,-234,-12,1.04,1,.805],
 [86,925,918,-1,558,-163,-7,1.06,1,.87],
 [90,923,893,1,572,-143,-5,1.06,.99,.87],
 [94,922,886,4,568,-128,13,1.05,.98,.87],
 [98,907,868,-3,536,-167,17,1.02,1,.87],
 [102,884,870,-14,436,-301,7,.98,1.05,.87],
 [107,866,838,-10,434,-299,3,1,1,.87],
 [111,866,793,-2,498,-228,13,1,1,.87],
 [114,859,728,12,510,-92,25,1.03,.96,.87],
 [117,850,502,21,491,24,32,1.09,.92,.87],
 [119,843,149,10,416,-20,-6,1.33,.58,.87],
 [120,855,86,3,440,-63,-9,1.35,.53,.87],
 [123,853,225,2,515,-50,-10,1.06,.97,.88],
 [127,852,112,4,460,-51,-10,1.21,.69,.89],
 [131,849,135,0,467,-33,-10,1.14,.8,.90],
 [141,848,132,0,469,-33,-10,1.16,.77,.91],
 [145,844,139,0,455,-56,-3,1.12,.84,.91],
 [150,810,164,-6,366,-330,-11,.97,1.1,.91],
 [154,794,156,-4,415,-268,-6,1.02,.95,.91],
 [159,718,236,10,472,-195,0,1.12,.88,.92],
 [163,694,510,-4,420,-325,4,.93,1.07,.915],
 [166,690,579,-6,397,-488,-7,.99,1.02,.91],
 [170,690,492,1,460,-351,4,1.04,.95,.91],
 [174,690,531,0,443,-402,-2,1,1,.91],
 [180,690,520,0,449,-386,0,1,1,.91]
 ]);
 let run=step(27,34,t)-step(59,64,t),flutter=step(99,101,t)-step(114,118,t), bob=run*wave(t-31,6);
 high-=bob*46+flutter*wave(t-99,4)*10; hY+=30*run*wave(t-30,6)+flutter*wave(t,4)*14;ang+=3*run*wave(t-30,6)+flutter*wave(t,4)*3;lean+=bob*3;
 let shock=k(t,[0,0],[117,0],[119,1],[123,0],[127,.54],[130,.18],[142,.18],[148,0],[180,0]);
 let vel=k(t,[0,0],[9,0],[13,50],[18,-12],[24,-57],[28,10],[32,65],[36,0],[61,-25],[65,34],[69,87],[78,0],[108,-5],[117,-108],[120,43],[127,-29],[132,11],[140,0],[148,70],[154,-27],[160,31],[164,64],[169,-37],[175,16],[180,0]);
 high-=100*(step(90,102,t)-step(109,118,t))+34*(step(68,73,t)-step(76,84,t))+62*(step(160,165,t)-step(166,170,t));
 return {cx,high,lean:rad(lean),hX,hY,ha:rad(ang),wide,tall,zoom,run,flutter,vel,shock}
}
function foot(x,y,a,s,far){
 local(x,y,rad(a),s,s);
 cartoon('M-10 -2 Q-19 25 -73 39 C-104 50 -116 92 -64 96 Q-31 93 9 78 C-26 113 -22 162 47 140 L130 111 Q170 115 189 98 C216 97 238 74 220 49 C209 35 196 45 183 39 Q145 16 117 28 Q57 20 10 -2Z',far?'#ffa208':orange,10);
 shape('M9 78Q48 41 71 50Q47 52 4 95Z');
 shape('M129 112Q153 94 109 86Q160 81 140 112Z');
 shape('M192 98Q211 67 169 53Q202 71 180 99Z');
 end();
}
function sprint(t,far){
 let s=(t-32+(far?6:0)+60)%12;
 // Kostka względem biodra (x, y), kąt pięty, staw skokowy (x, y).
 return val(s,[[0,24,381,0,338,96],[1,-74,411,1,246,153],[2,-199,393,18,124,151],[3,-358,322,46,0,104],[4,-478,160,79,-125,40],[5,-470,-8,114,-183,57],[6,-337,-88,131,-117,143],[7,-214,-60,118,20,169],[8,-35,19,88,162,94],[9,231,141,50,253,-46],[10,364,264,-24,255,-50],[11,198,360,-19,285,11],[12,24,381,0,338,96]])
}
function leg(t,z,far){
 let [x,y,a,kx,ky]=val(t,far?[
 [0,128,355,0,361,42],[15,128,409,0,335,108],[19,140,390,0,353,87],
 [26,232,131,0,388,-93],[28,208,120,0,408,-96],[32,-299,-32,122,100,159],
 [57,118,330,-10,305,11],[61,310,227,-25,349,12],[64,14,174,10,310,-22],[66,-213,325,20,181,137],
 [69,-333,366,68,-7,208],[75,-441,178,134,-121,131],[82,-431,77,160,-152,81],[91,-453,102,148,-148,93],[98,-354,155,122,-52,163],[103,177,351,-28,269,86],[109,363,232,-44,315,-41],[113,121,307,-5,259,34],[116,-301,201,96,-31,128],[119,-379,-164,118,-182,6],
 [122,-415,-46,162,-140,67],[126,-370,19,182,-130,36],[129,-402,13,170,-142,47],[140,-408,15,175,-141,42],[148,-303,43,127,-46,80],[153,31,34,32,200,75],[158,141,73,0,323,-88],[165,128,407,0,346,80],[170,128,327,0,349,18],[180,128,355,0,361,42]
 ]:[
 [0,-212,398,0,78,217],[15,-212,452,0,70,239],[19,-201,433,0,86,231],[26,-99,174,0,172,46],[28,-95,163,0,178,7],[32,13,330,0,271,211],
 [57,-126,365,19,217,129],[60,-385,150,78,-110,57],[62,-206,-85,118,44,138],[65,159,165,-9,288,-23],[67,-72,381,15,205,101],
 [69,-219,405,55,22,253],[76,-438,249,125,-137,168],[84,-522,33,179,-255,53],[93,-510,86,171,-253,94],[99,-510,78,154,-255,131],[103,-503,36,151,-252,123],[108,-387,200,98,-82,180],[114,-481,133,120,-174,133],[117,-494,-34,140,-241,89],[120,-440,-214,108,-255,10],[123,-436,-111,149,-240,40],[127,-459,3,185,-256,0],[132,-481,30,173,-250,55],[142,-488,32,175,-242,56],[150,-392,44,154,-173,83],[154,-273,56,84,-20,51],[159,-205,114,0,98,-49],[165,-212,444,0,71,244],[170,-212,370,0,110,156],[180,-212,398,0,78,217]
 ]);
 let f=step(28,32,t)-step(57,62,t);
 if(f>0){let s=sprint(t,far);s[0]+=far?36:-10;s[3]+=far?26:-37;s[1]-=far?30:0;[x,y,a,kx,ky]=[x,y,a,kx,ky].map((n,i)=>mix(n,s[i],f))}
 let ff=z.flutter*wave(t+(far?0:3),6);y+=ff*86;x-=ff*42;a+=ff*28;ky+=ff*48;
 if(t<=26||t>=158)y=z.high-(far?165:122);
 const sz=far?.78:.86, angle=rad(a);
 let [o,p]=rot(8,16,angle),ex=x+o,ey=y+p;
 let [ax,ay]=rot(far?57:-63,19,z.lean);
 if(t>26&&t<158){
 let bottom=0;for(let pt of [[-98,73],[-66,93],[6,140],[41,145],[138,112],[187,97],[223,78],[220,46]])bottom=max(bottom,rot(...pt,angle)[1]*sz)
 y=min(y,z.high-bottom-(far?35:0));ey=y+p;ky=min(ky,z.high-33)
 }
 let fill=far?'#ffa208':orange;
 let d=`M${ax} ${ay} L${kx} ${ky} L${ex} ${ey}`;
 line(d,far?37:41);el(kx,ky,far?21:24,far?21:24,ink);
 foot(x,y,a,sz,far);
 line(d,far?20:23,fill);el(kx,ky,far?12:15,far?12:15,fill);
}
function wing(t,far,z){
 let flap=k(t,[0,0],[22,0],[27,18],[33,0],[60,0],[64,-14],[67,88],[70,-78],[73,84],[76,-58],[80,46],[84,13],[89,2],[96,6],[99,53],[101,-83],[103,82],[105,-76],[107,78],[109,-75],[111,80],[113,-69],[115,90],[117,120],[120,9],[123,27],[127,-9],[134,4],[141,0],[149,-13],[157,7],[162,61],[165,-31],[168,19],[172,-5],[180,0]);
 let a=rad((far?23:-5)+flap+z.run*14*wave(t,6)+(t<22?sin(t*.32)*3:0));
 let l=1+cap(abs(flap)/75)*.7;
 local(far?156:129,far?-47:-12,a,l*.82,.82+.16*z.flutter);
 if(far)local(0,0,-.045,.92,.9)
 cartoon('M0 4 Q-36 -52 -117 -65 C-197 -78 -238 -62 -209 -40 C-287 -45 -264 -9 -250 -5 C-313 18 -239 55 -146 45 Q-57 43 2 9',far?'#efdfc4':snow,8);
 shape('M-211 -39Q-246 -77 -130 -67Q-187 -56 -153 -44Q-86 -27 -131 -23Q-196 -27 -177 -3Q-169 8 -189 11Q-219 18 -188 46C-239 55 -313 18 -250 -5C-264 -9 -287 -45 -209 -40');
 if(far)end();end()
}
function trunk(t,z){
 let {hX,hY,lean,wide,tall,ha}=z;
 local(0,0,lean,wide,tall);
 local(-124,-9,rad(-17+3*wave(t,10)+z.run*9*wave(t-1,6)+k(t,[0,0],[16,-9],[26,28],[38,0],[73,-11],[85,12],[118,-18],[121,26],[135,0],[180,0])));
 shape('M12 19Q-62 -54 -112 -64 C-172 -83 -99 -153 -28 -55 C-35 -182 -135 -217 -78 -236 C-33 -252 -7 -176 6 -119 C35 -204 143 -184 102 -136 Q7 -97 7 11Z');end();
 cartoon('M-124 22 Q-146 -19 -101 -46 Q-48 -72 7 -73 Q111 -87 158 -44 Q178 -4 150 0 Q133 3 115 31 L119 48 Q109 47 95 39 Q60 72 22 75 L38 58 Q-15 80 -60 52 L-62 65 L-84 47 L-87 55 Q-109 37 -112 16 L-122 32Z',snow,8);
 end();
 let [bx,by]=rot(123*wide,-31*tall,lean),[ox,oy]=rot(-63,121,ha),nx=hX+ox,ny=hY+oy;
 let dx=nx-bx,dy=ny-by,ang=atan2(dy,dx),len=hypot(dx,dy),off=min(52,len*.24);
 local(bx,by,ang);
 let neck=`M-12 0 L${len*.38} ${-off} L${len*.87} ${off*.06} L${len+3} 0`;
 line(neck,47);line(neck,30,snow);end();
 local(0,0,lean,wide,tall);el(108,-25,48,31,snow);end();
}
function rooster(t,z){
 local(0,0,z.lean); wing(t,true,z);end();
 leg(t,z,true);leg(t,z,false);
 trunk(t,z);
 face(t,z);
 local(0,0,z.lean);wing(t,false,z);end()
}
function render(t){
 let z=pose(t);
 c=ac;c.clearRect(0,0,W,H);c.lineJoin='round';c.lineCap='round';
 local(z.cx,1290-z.high*z.zoom,0,z.zoom);rooster(t,z);end();
}

// Każda poza w paczce ma 24 piksele przezroczystego marginesu wokół sylwetki.
function wytnij() {
  const rgba = ac.getImageData(0, 0, W, H).data;
  let left = W, right = -1, top = H, bottom = -1;
  for (let y = 0; y < H; y++) {
    for (let x = 0; x < W; x++) {
      if (rgba[4 * (y * W + x) + 3] === 0) continue;
      left = min(left, x);
      right = max(right, x);
      top = min(top, y);
      bottom = max(bottom, y);
    }
  }
  if (right < left) throw new Error('Brak postaci na klatce');
  const width = right - left + 1, height = bottom - top + 1;
  const png = createCanvas(width + 48, height + 48);
  png.getContext('2d').drawImage(art, left, top, width, height, 24, 24, width, height);
  return png;
}

if (require.main === module) {
  const dir = path.join(__dirname, 'eksport');
  fs.mkdirSync(dir, {recursive: true});
  for (const [numer, czas] of KLATKI.entries()) {
    render(czas);
    const nazwa = 'Kurczak_' + String(numer).padStart(2, '0') + '.png';
    fs.writeFileSync(path.join(dir, nazwa), wytnij().toBuffer('image/png'));
  }
  console.log('Zapisano ' + KLATKI.length + ' póz w ' + dir);
}
