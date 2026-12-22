// Lossless crop of existing pixels only. Example from the repository root:
// node reserve/extract.mjs fps-allies/m3-hip /tmp/m3.png
import {readFileSync,writeFileSync} from 'node:fs';
import {execFileSync} from 'node:child_process';
import {createHash} from 'node:crypto';
import {fileURLToPath} from 'node:url';
const local=name=>fileURLToPath(new URL(name,import.meta.url));
const {sheets}=JSON.parse(readFileSync(local('manifest.json'),'utf8'));
const [query,output,mode]=process.argv.slice(2);
if(!output){
 for(const [key,sheet] of Object.entries(sheets)){
  for(const name of Object.keys(sheet.frames)){
   const id=key+'/'+name;
   if(id.includes(query||''))console.log(id);
  }
 }
 process.exit(0);
}
const [key,frame,extra]=query.split('/');
const sheet=sheets[key];
if(extra||!sheet?.frames?.[frame]?.rect||!output.endsWith('.png')||(mode&&mode!=='--trim'))
 throw Error('Use sheet/frame target.png [--trim] or supply a search word alone');
const input=local(sheet.path);
if(createHash('sha256').update(readFileSync(input)).digest('hex')!==sheet.sha256)
 throw Error('Image changed. Check its layout and rebuild the manifest first.');
const [x,y,w,h]=sheet.frames[frame][mode?'ink':'rect'];
const args=[input];
const excluded=sheet.frames[frame].exclude;
if(excluded){
 const [a,b,c,d]=excluded;
 args.push('-region',c+'x'+d+'+'+a+'+'+b,'-channel','A','-evaluate','set','0','+channel','+region');
}
const pixels=execFileSync('convert',[...args,'-crop',w+'x'+h+'+'+x+'+'+y,'+repage','png:-'],{maxBuffer:16000000});
writeFileSync(output,pixels,{flag:'wx'});
