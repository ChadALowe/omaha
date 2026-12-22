import {isOriginal,loadImage} from './assets.js';

// The two generated sheets share the same uniforms but use different cell
// sizes. Pack once at startup. Each unit animates by changing its own UVs.
const CELL = 192, COLUMNS = 10;
const stockPixels = { german: 2745938723, ally: 1454457372 };

export async function loadInfantry(art, textures) {
  try {
    const [soldiers, actions] = await Promise.all([loadImage('art/soldiers.webp'), loadImage('art/actions.webp')]);
    const atlas = document.createElement('canvas');
    atlas.width = COLUMNS * CELL;
    atlas.height = 2 * CELL;
    const ctx = atlas.getContext('2d');
    const columns = [0, 313, 627, 923, 1254], rows = [0, 320, 627, 947, 1254];
    for (let team = 0; team < 2; team++) {
      const y = team * CELL;
      for (let pose = 0; pose < 8; pose++) {
        const i = pose % 4, j = team * 2 + (pose >> 2);
        const w = columns[i + 1] - columns[i], h = rows[j + 1] - rows[j];
        ctx.drawImage(actions, columns[i], rows[j], w, h, pose * CELL, y, CELL, CELL);
      }
      // Back view and a second stride drawn from the two boots in the rear portrait.
      const sy = team ? 518 : 0, bx = 8 * CELL, split = Math.round(CELL * .65);
      ctx.drawImage(soldiers, 512, sy, 512, 505, bx, y, CELL, CELL);
      const stride = bx + CELL;
      ctx.drawImage(atlas, bx, y, CELL, split, stride, y, CELL, split);
      for (let side = 0; side < 2; side++) {
        const x = side * CELL / 2;
        ctx.drawImage(atlas, bx + x, y + split, CELL / 2, CELL - split,
          stride + x, y + split, CELL / 2, CELL - split - (side ? 10 : 0));
      }
    }
    const defaults = Object.keys(stockPixels).filter(name => isOriginal(art[name],stockPixels[name],512,64));
    for (const name of defaults) {
      textures[name].image = atlas;
      textures[name].needsUpdate = true;
    }
    return atlas;
  } catch (error) {
    console.warn('Infantry sheet unavailable. Using campaign sprite strips.', error);
    return null;
  }
}

// Pose 0/1 advance, 2/3 run, 4 shoulder, 5 handle weapon, 6 kneel, 7 down,
// 8/9 rear. Do not show a frontal aiming pose to somebody behind the shooter.
export function poseInfantry(u, viewer, time) {
  const sprite = u.spr, mat = sprite.material, map = mat.map;
  const target = u.moving && u.wp.length ? u.wp[0] : u.target;
  const angle = target ? Math.atan2(target.x - u.x, target.z - u.z) : u.faceA;
  const relative = angle - Math.atan2(viewer.x - u.x, viewer.z - u.z);
  const facing = Math.cos(relative), side = Math.sin(relative) < 0 ? -1 : 1;
  const stride = Math.floor(u.anim) & 3, walking = u.moving || u.state === 'move';
  const kick = Math.max(0, u.fireFlash / .08);
  let pose = 1, flip = 1, lift = 0, tilt = 0, offset = 0;
  if (u.dead) {
    const t = u.deathT, fall = Math.min(1, Math.max(0, (t - .13) / .4));
    flip = u.fallSide;
    if (t < .13) {
      pose = 5;
      tilt = flip * t * 1.65;
      lift = -.12 * t / .13;
    } else if (fall < 1) {
      pose = 6;
      tilt = flip * (.17 + 1.24 * fall * fall);
      offset = -flip * .18 * fall;
      lift = .26 * fall * fall - .05;
    } else {
      pose = 7;
      offset = -flip * .6;
      lift = -.12 + .05 * Math.sin(Math.min(1, (t - .53) / .16) * Math.PI);
    }
  } else if (u.loading > 0) {
    pose = facing < -.55 ? 8 : 5;
    tilt = .06 * Math.sin(u.loading * 8);
    lift = -.8 * u.duck - .04 * Math.abs(Math.sin(u.loading * 6));
  } else if (u.duck > .45) {
    pose = 6;
    flip = side;
    lift = .48 - .8 * u.duck;
  } else if (facing < -.58) {
    pose = walking && (stride & 1) ? 9 : 8;
    if (walking && stride === 3) flip = -1;
    tilt = -.045 * kick;
  } else if (facing < .58) {
    pose = walking ? 2 + (stride & 1) : u.target ? 2 : 1;
    flip = side;
  } else if (u.frame === 3 || u.frame === 4) {
    pose = 4;
    tilt = .045 * kick;
  } else if (walking) {
    pose = stride & 1;
    flip = stride > 1 ? -1 : 1;
  }
  if (!u.dead && !(u.loading > 0) && u.duck <= .45) {
    lift = -.8 * u.duck + (walking ? .045 * Math.abs(Math.sin(u.anim * Math.PI / 2)) : 0);
    tilt += walking ? .024 * Math.sin(u.anim * Math.PI / 2) : .007 * Math.sin(time * 3 + u.anim);
  }
  if (!u.dead) tilt += u.fallSide * .1 * u.hitT / .18;
  map.repeat.set(flip / COLUMNS, .5);
  map.offset.set((pose + (flip < 0 ? 1 : 0)) / COLUMNS, u.team === 'de' ? .5 : 0);
  mat.rotation = tilt;
  sprite.scale.set(2, 2, 1);
  sprite.position.set(u.x + offset * Math.cos(angle - relative), u.y + lift,
    u.z - offset * Math.sin(angle - relative));
}

// Modern artwork supplies a rear-facing team and front-facing contractors.
// Keep the opposite views from the original strips for flanking encounters.
export async function loadModernInfantry(art,textures){
 const source=await loadImage('art/units-modern.webp').catch(()=>null);
 const atlases=new Set();
 if(!source)return atlases;
 for(const [team,name] of ['ally_sas','contractor'].entries()){
  if(art[name].custom)continue;
  const atlas=document.createElement('canvas');
  atlas.width=8*CELL;atlas.height=2*CELL;
  const ctx=atlas.getContext('2d'), base=art[name].img;
  for(let i=0;i<8;i++){
   const row=2*team+(i>>2);
   const sx=Math.round(i%4*313.5),sy=Math.round(row*313.5);
   // Anchor boots and fallen bodies to the same ground plane.
   const foot=[[306,303,305,308,309,308,278,288],[306,305,293,310,310,308,296,284]][team][i];
   ctx.drawImage(source,sx,sy,313,foot,i*CELL, CELL-foot*.6,CELL,foot*.6);
   ctx.drawImage(base,i*64,0,64,64,i*CELL,CELL,CELL,CELL);
  }
  textures[name].image=atlas;
  textures[name].needsUpdate=true;
  atlases.add(atlas);
 }
 return atlases;
}

export function poseModern(u,viewer){
 const s=u.spr,mat=s.material,map=mat.map;
 const goal=u.target||u.wp[0];
 const angle=goal?Math.atan2(goal.x-u.x,goal.z-u.z):u.faceA;
 const rel=angle-Math.atan2(viewer.x-u.x,viewer.z-u.z);
 const reverse=!u.dead&&(u.team==='de'?Math.cos(rel)<-.5:Math.cos(rel)>.5);
 const moving=u.moving||u.state==='move';
 const pose=reverse?u.frame:u.dead?(u.deathT<.22?6:7):u.loading>0?5:u.duck>.45?6:
   u.fireFlash>0?4:moving?1+(Math.floor(u.anim)&1):u.frame===3?3:0;
 const flip=!reverse&&!u.dead&&Math.sin(rel)<0?-1:1;
 map.repeat.set(flip/8,.5);map.offset.set((pose+(flip<0?1:0))/8,reverse?0:.5);
 mat.rotation=u.dead&&pose===6?u.fallSide*u.deathT*2:0;
 s.scale.set(2,2,1);
 s.position.set(u.x,u.y-(reverse?.8*u.duck:0),u.z);
}
