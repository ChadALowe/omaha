import {isOriginal,loadImage} from './assets.js';
import * as THREE from 'three';

// The stock Aseprite pack lives in sprites/ beside player replacements.
// Compare decoded pixels, so edited PNGs (including larger exports) always win.
const stock={
  tex_wood:0x593aafbe, tex_sandbag:0x526a9754, tex_stone:0x1caf79e4,
  tex_armor:0x1025b278, tex_alu:0xbb661a97, tex_hull:0xabac5fb2,
  tex_tarp:0x43e91445, tex_roof:0xca27516c, tex_metal:0x71296a3a,
  tex_concrete:0xf1a5754e, gd_cobble:0x9750f5a9
};
function sheet(name){
  return loadImage('art/'+name+'.webp').catch(()=>null);
}

// Independent mip chains keep adjacent panels out of distant, oblique surfaces.
// The source sheets are 1254px square. The facade has its seam at y=578.
function tile(img,x,y,w,h,size=384,filter='none'){
  const canvas=document.createElement('canvas');
  canvas.width=canvas.height=size;
  const ctx=canvas.getContext('2d');
  ctx.filter=filter;
  ctx.drawImage(img,x,y,w,h,0,0,size,size);
  return canvas;
}

export async function loadEnvironment(art,building,modern,anisotropy){
  const [town,facade,truck]=await Promise.all(['town','facade','truck'].map(sheet));
  const original=Object.fromEntries(Object.keys(stock).map(key=>[key,isOriginal(art[key],stock[key])]));
  const replace=(name,image)=>{
    if(!original[name])return;
    const entry=art[name];
    entry.img=image;
    entry.listeners.forEach(update=>update(image));
  };
  function map(image,period=2){
    const t=new THREE.CanvasTexture(image);
    t.wrapS=t.wrapT=THREE.RepeatWrapping;
    t.colorSpace=THREE.SRGBColorSpace;
    t.anisotropy=anisotropy;
    t.magFilter=THREE.NearestFilter;
    t.minFilter=THREE.LinearMipmapLinearFilter;
    t.repeat.setScalar(2/period);
    return t;
  }

  const ground={};
  if(town){
    const slate=tile(town,4,630,619,620);
    replace('tex_stone',tile(town,3,3,621,621));
    replace('tex_roof',slate);
    if(original.tex_roof){
      building.slate.map=map(slate,2.55);
      building.slate.color.setHex(0xd1dfff);
    }
    const lime=tile(town,632,4,618,618,384,'saturate(56%)');
    building.plaster.map=map(lime,5.8);
    building.pale.map=map(tile(town,632,4,618,618,384,'saturate(21%) brightness(112%)'),6.4);
    if(original.tex_concrete){
      // Modern blocks use the intact render, without wartime exposed brick.
      const render=map(tile(town,862,6,267,267,256,'grayscale(1) brightness(117%)'),5);
      for(const key of ['facade','bronze','cream'])modern[key].map=render;
    }
    if(original.gd_cobble)ground.road=map(tile(town,631,631,619,619));
    ground.grit=tile(town,158,14,246,76,128,'grayscale(1)');
  }
  if(facade){
    building.glass.map=map(tile(facade,4,4,618,570,256,'saturate(56%)'));
    building.glass.color.setHex(0xdfe8ff);
    building.lit.map=map(tile(facade,631,4,619,570,256));
    building.lit.emissiveMap=building.lit.map;
    building.lit.emissive.setHex(0xffdfb0);
    if(original.tex_wood){
      building.shutter.map=map(tile(facade,4,582,304,667,192));
      building.shutter.color.setHex(0xe4f3f1);
    }
    modern.glass.map=map(tile(facade,177,40,105,128,128,'grayscale(1) brightness(180%)'));
    modern.glass.color.setHex(0x6990a3);
  }
  if(truck){
    replace('tex_wood',tile(truck,4,631,619,619,384,'saturate(70%) brightness(118%)'));
    replace('tex_sandbag',tile(truck,631,631,619,619));
    replace('tex_metal',tile(truck,5,4,616,619,256,'saturate(40%)'));
    // These skins are multiplied by faction, paint and airframe colours in vmat.
    replace('tex_armor',tile(truck,4,4,619,619,384,'grayscale(85%) brightness(235%)'));
    replace('tex_tarp',tile(truck,631,4,619,619,384,'saturate(50%) brightness(178%)'));
    const panels=tile(truck,385,4,238,617,256,'grayscale(1) brightness(235%)');
    replace('tex_alu',panels);
    replace('tex_hull',tile(truck,385,4,238,617,256,'grayscale(1) brightness(122%)'));
  }
  return ground;
}
