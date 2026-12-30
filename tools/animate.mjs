// Archived Neil pixel reference. Run with node tools/animate.mjs from the project root.
// Pose timing follows the supplied Warrior movement reference. No external sprites needed.
import {writeFileSync} from 'node:fs'
import {crc32, deflateSync} from 'node:zlib'

const clips = {
 idle:[6,6], run:[8,14], attack:[12,15,0], death:[11,12,0], hurt:[4,20,0],
 jump:[3,10,0], up_to_fall:[2,14,0], fall:[3,9], edge_grab:[5,22,0], edge_idle:[6,6],
 wall_slide:[3,9], crouch:[6,15,0], dash:[7,28,0], dash_attack:[10,20,0],
 slide:[5,15,0], ladder_grab:[8,10], drown:[12,10,0]
}
const W=88,H=56,width=12*W,height=Object.keys(clips).length*H
const raw=Buffer.alloc(height*(width*4+1))
const ink=0x101626, hair=0x211e28, skin=0xf1ae6c, teal=0x217778, red=0xd92c32
const gold=0xf5bb60, leather=0x904c30, dark=0x42273a, light=0x54bab1
const {sin,cos,PI,round}=Math
let col,row
function pixel(x,y,c){
 x=round(x)+44;y=50-round(y)
 if(x<0||x>=W||y<0||y>=H)return
 raw.writeUInt32BE(c*256+255,(row*H+y)*(width*4+1)+1+(col*W+x)*4)
}
function line(x,y,u,v,c,d=1){
 const n=Math.max(Math.ceil(Math.max(Math.abs(u-x),Math.abs(v-y))),1)
 for(let j=0;j<=n;j++)for(let a=0;a<d;a++)for(let b=0;b<d;b++){
  if(d>3&&(a===0||a===d-1)&&(b===0||b===d-1))continue
  pixel(x+(u-x)*j/n+a-(d>>1),y+(v-y)*j/n+b-(d>>1),c)
 }
}
function stem(x,y,u,v,c,d){line(x,y,u,v,ink,d+2);line(x,y,u,v,c,d)}
function head(x,y,blink){
 const palette={x:ink,h:hair,b:0x4d3934,s:skin,o:0xc06743,l:0xffda92}
 const rows=['    x x  x',' xxhxhxxhxx','  xbhhhhhhhx','xxhhhbhhbhhhx',' xhhbhhhhhhxx','xxhhhhhhxhsx',' xhhhxhxoslx','xhhhoohsssx',' xhhxossssx','  xhxxosslx','    xxoosx','      xxx']
 rows.forEach((r,j)=>[...r].forEach((p,k)=>{if(p!=' ')pixel(x+k-6,y+6-j,palette[p])}))
 pixel(x+3,y-1,blink?skin:ink);pixel(x+3,y-2,ink)
}
function sword(x,y,angle,len,swing){
 const a=angle*PI/180
 if(swing)for(let j=0;j<36;j++){
  let t=a+j*0.049*swing, l=len+1-j*0.10
  line(x+l*cos(t),y+l*sin(t),x+(l-1-j/7)*cos(t),y+(l-1-j/7)*sin(t),j<12?0xffffff:j<24?0xabf6ee:0x4caabd)
 }
 stem(x,y,x+cos(a)*len,y+sin(a)*len,0xbdd5e5,2)
 line(x,y+1,x+cos(a)*len,y+1+sin(a)*len,0xfff4d0)
 stem(x+cos(a)*2-sin(a)*3,y+sin(a)*2+cos(a)*3,x+cos(a)*2+sin(a)*3,y+sin(a)*2-cos(a)*3,gold,1)
}
function render(state,i,n){
 const f=i*2*PI/n, k=sin(f), b=cos(f)
 let x=0,y=15,h=10,lean=1,l=[-4,2],r=[4,2],a=[-3,-9],z=[5,-8],angle=null,sw=0
 const air=['jump','up_to_fall','fall'].includes(state), edge=state.startsWith('edge')
 if(state==='idle')h+=[1,1,0,-1,-1,0][i]
 if(state==='run'){
  const feet=[[-10,2],[-12,7],[-8,9],[-2,5],[7,2],[11,5],[6,2],[0,2]]
  l=feet[i];r=feet[(i+4)%8];h=8;lean=5;y+=[0,1,-1,-2,0,2,0,-2][i]
  a=[-9*b, -5+3*b];z=[9*b,-5-3*b]
 }
 if(air){
  const t=state==='jump'?i:state==='fall'?5+i:3+i
  y=17;lean=3;h=9;l=[-8,3+t*.45];r=[6,10-t*.95]
  a=[-8,-7+t*1.7];z=[8,2-t*.8]
 }
 if(state==='crouch'){
  const down=[3,6,8,9,9,4][i];y-=down;lean=down*.45;h=9-down*.27;l=[-6,2];r=[6,2];z=[7,-5]
 }
 if(state==='slide'){
  y=[6,5,5,7,11][i];lean=[-6,-7,-6,-3,3][i];h=[5,5,5,7,8][i]
  l=[-4,2];r=[15-i,2];a=[-6,-5];z=[9,-4]
 }
 if(state==='dash'||state==='dash_attack'){
  lean=8;h=6;y=14+sin(f);l=[-13,4+i%3];r=[5,3];a=[-10,-5];z=[-6,-7]
  if(state==='dash_attack'){
   angle=[148,155,130,34,5,-12,-17,-24,-49,-64][i];sw=i>=3&&i<6?1:0
   if(i>2){z=[10,-3];r=[12,2];l=[-10,2];lean=5}
  }
 }
 if(state==='attack'){
  angle=[106,131,150,159,116,28,-4,-37,-63,6,56,92][i]
  z=[[2,2],[-2,0],[-6,-3],[-6,-4],[0,1],[8,0],[11,-3],[9,-6],[6,-8],[10,-5],[7,0],[3,1]][i]
  lean=[-1,-2,-3,-2,0,4,6,6,4,6,4,2][i]
  h=i<5?10:8;y=i<5?15:13;l=[-9,2];r=[8,2];a=[-8,-6];sw=[5,6,7].includes(i)?1:i>=9?-1:0
 }
 if(state==='hurt'){lean=[-2,-6,-4,-2][i];z=[7,-4];r=[7,2+i%2];h=9}
 if(state==='death'){
  let t=Math.min(1,i/9);y=15-10*t+sin(t*PI)*4;h=10*(1-t);lean=-13*t
  l=[9*t-4,2+sin(t*PI)*6];r=[5+9*t,2];a=[-8,-3];z=[6,-4]
 }
 if(state==='drown'){
  y=14+sin(f*2);h=8;lean=-2+2*k;z=[6,6+5*b];a=[-7,6-6*b]
  l=[-4+3*k,3];r=[4,4+3*b]
 }
 if(edge||state==='wall_slide'){
  let reach=state==='edge_grab'?(4-i):0
  y=14+k;h=10;lean=1;x=-reach;l=[-3-reach*2,2+reach*2];r=[4,6]
  z=[6-x,edge?35-y-h:2];a=[4,-4]
 }
 if(state==='ladder_grab'){
  y=16+b*1.5;lean=0;l=[-4,6+4*k];r=[4,6-4*k];a=[-6,3-5*k];z=[6,3+5*k]
 }
 const sx=x+lean, sy=y+h
 function leg([px,py],near){
  let knee=(x+px)*.5+Math.max(1,(14-y+py)*.55),ky=(y+py)/2+2
  if(state==='death')ky=Math.min(ky,y+1)
  stem(x,y,knee,ky,near?0x30394a:0x242534,4)
  stem(knee,ky,px,py+2,near?0x394658:0x282937,3)
  stem(px,py+3,px,py,near?leather:dark,3)
  stem(px,py,px+3,py,near?leather:dark,2)
  line(px-1,py+4,px+1,py+4,near?0xdb8544:leather)
 }
 function arm([u,v],near){
  let ex=sx+u/2-2,ey=sy+v/2-2
  stem(sx,sy-2,ex,ey,near?teal:0x163e50,3)
  stem(ex,ey,sx+u,sy+v,near?0x266369:0x173e50,3)
  line(ex,ey+1,sx+u,sy+v+1,near?light:teal)
  stem(sx+u,sy+v,sx+u,sy+v,skin,2)
 }
 leg(l,false);leg(r,true);arm(a,false)
 stem(x,y-1,sx,sy-2,teal,8)
 line(x-3,y-1,sx-2,sy-2,0x15394a,3)
 line(x+3,y,sx+3,sy-2,light)
 for(let j=0;j<3;j++)pixel(x+2+lean*j/3,y+j*3,gold)
 stem(x-5,y-1,x+3,y,0x18545d,3)
 line(x-4,y+1,sx+2,sy-2,leather,2)
 stem(x-7,y+1,x-3,y+1,leather,5)
 line(x-8,y+2,x-2,y+2,0xd98547);pixel(x-5,y,gold)
 head(sx+lean*.30,sy+(state==='death'?5-i*.38:5),state==='death'||state==='idle'&&i===4)
 let len=air?17:state==='idle'?16:21
 for(let j=len;j>=0;j--){
  const q=j/len,cy=sy+q*2*sin(f-q*6)+(state==='fall'?q*10:state==='idle'?-4*q:0)
  line(sx-j,cy-1,sx-j,cy+1,0x751c2b,2);line(sx-j,cy,sx-j,cy+1,red)
  if(j<12)pixel(sx-j,cy+1,0xff6744)
 }
 line(sx-4,sy,sx+3,sy-1,red,3)
 arm(z,true)
 if(angle!==null)sword(sx+z[0],sy+z[1],angle,19,sw)
 if(['slide','dash','wall_slide'].includes(state))for(let j=0;j<6;j++)pixel(-10-j*2,(j*3+i)%6,0xa4c9c7)
}
let sub='',anims=[]
for(const [key,[count,fps,loop=1]] of Object.entries(clips)){
 row=anims.length
 const frames=[]
 for(col=0;col<count;col++){
  render(key,col,count)
  let id=key+col
  sub+='[sub_resource type="AtlasTexture" id="'+id+'"]\natlas = ExtResource("1")\nregion = Rect2('+[col*W,row*H,W,H].join(', ')+')\nfilter_clip = true\n\n'
  frames.push('{"duration": 1.0, "texture": SubResource("'+id+'")}')
 }
 anims.push('{"name": &"'+key+'", "speed": '+fps+'.0, "loop": '+loop+', "frames": ['+frames.join(', ')+']}')
}
const int=v=>{let b=Buffer.alloc(4);b.writeUInt32BE(v);return b}
function chunk(tag,bytes){const data=Buffer.concat([Buffer.from(tag),bytes]);return Buffer.concat([int(bytes.length),data,int(crc32(data))])}
writeFileSync('art/scarf.png',Buffer.concat([Buffer.from('89504e470d0a1a0a','hex'),chunk('IHDR',Buffer.concat([int(width),int(height),Buffer.from([8,6,0,0,0])])),chunk('IDAT',deflateSync(raw)),chunk('IEND',Buffer.alloc(0))]))
writeFileSync('player/scarf.tres','[gd_resource type="SpriteFrames" format=3]\n[ext_resource type="Texture2D" path="res://art/scarf.png" id="1"]\n\n'+sub+'[resource]\nanimations = ['+anims.join(',\n')+']\n')
