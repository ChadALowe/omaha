// Rebuild the manifest without changing the images. Requires Node and ImageMagick.
import {readFileSync,writeFileSync,readdirSync,existsSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import {fileURLToPath} from 'node:url';
process.chdir(fileURLToPath(new URL('.',import.meta.url)));
const layouts=JSON.parse(readFileSync('layouts.json','utf8'));
const sheets={};
for(const folder of ['sheets','originals']){
 for(const file of readdirSync(folder).sort()){
  if(!file.endsWith('.png'))continue;
  const id=file.slice(0,-4),path=folder+'/'+file;
  if(!layouts[id])throw Error('Unmapped sheet '+id);
  const [cols,labels,opts={}]=layouts[id], names=labels.split(' '),rows=names.length/cols;
  if(!Number.isInteger(rows)||new Set(names).size!==names.length)throw Error(id);
  const bytes=readFileSync(path);
  const width=bytes.readUInt32BE(16),height=bytes.readUInt32BE(20);
  const hash=createHash('sha256').update(bytes).digest('hex');
  const alpha=execFileSync('convert',[path,'-alpha','extract','-depth','8','gray:-'],{maxBuffer:16000000});
  if(alpha.length!==width*height)throw Error(path);
  const cutout=alpha.some(value=>value<10);
  function projection(axis,a,b){
   const vertical=axis==='x',data=new Uint32Array(vertical?width:height);
   for(let y=vertical?a:0;y<(vertical?b:height);y++)
    for(let x=vertical?0:a;x<(vertical?width:b);x++)
     if(alpha[y*width+x]>90)data[vertical?x:y]++;
   return data;
  }
  function split(data,n,override){
   if(override)return [0,...override,data.length];
   const step=data.length/n,edges=[0];
   for(let i=1;i<n;i++){
    const center=Math.round(step*i);
    let best=center;
    const score=x=>data[x]*10+Math.abs(x-center)/step;
    if(cutout)for(let x=Math.round(center-.28*step);x<center+.28*step;x++)
     if(score(x)<score(best))best=x;
    edges.push(best);
   }
   return [...edges,data.length];
  }
  const ys=split(projection('y',0,width),rows,opts.y);
  const frames={};
  for(let j=0;j<rows;j++){
   const xs=split(projection('x',ys[j],ys[j+1]),cols,opts['row'+j]||opts.x);
   for(let i=0;i<cols;i++){
    const name=names[j*cols+i];
    const rect=opts[name]||[xs[i],ys[j],xs[i+1]-xs[i],ys[j+1]-ys[j]];
    const [x,y,w,h]=rect;
    if(w<1||h<1||x<0||y<0||x+w>width||y+h>height)throw Error(id+'/'+name);
    const exclude=opts.exclude?.[name];
    if(exclude){
     const [a,b,c,d]=exclude;
     if(a<x||b<y||c<1||d<1||a+c>x+w||b+d>y+h)throw Error('Invalid exclusion for '+name);
    }
    let left=x+w,right=-1,top=y+h,bottom=-1;
    for(let v=y;v<y+h;v++)for(let u=x;u<x+w;u++){
     if(exclude){
      const [a,b,c,d]=exclude;
      if(u>=a&&v>=b&&u<a+c&&v<b+d)continue;
     }
     if(alpha[v*width+u]<90)continue;
     left=Math.min(u,left);top=Math.min(v,top);right=Math.max(right,u);bottom=Math.max(bottom,v);
    }
    if(right<0)throw Error('Empty '+id+'/'+name);
    frames[name]={rect,exclude,ink:[left,top,right-left+1,bottom-top+1]};
   }
  }
  sheets[id]={path,width,height,cutout,sha256:hash,frames};
 }
}
const manifest={version:1,sheets};
const json=JSON.stringify(manifest,null,2).replace(/\[\s*(\d+),\s*(\d+),\s*(\d+),\s*(\d+)\s*\]/g,'[$1,$2,$3,$4]')+'\n';
if(process.argv.includes('--check')){
 if(!existsSync('manifest.json')||readFileSync('manifest.json','utf8')!==json)throw Error('Stale manifest');
}else writeFileSync('manifest.json',json);
console.log(Object.keys(sheets).length+' sheets, '+Object.values(sheets).reduce((s,m)=>s+Object.keys(m.frames).length,0)+' frames');
