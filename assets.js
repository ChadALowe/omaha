// The optional standalone build supplies the same image paths as embedded data.
export function imageURL(path) {
  return globalThis.omahaImages ? globalThis.omahaImages[path] : path;
}

export async function loadImage(path) {
  const image = new Image();
  image.src = imageURL(path);
  await image.decode();
  return image;
}

// Compare the shipped PNGs with any local Aseprite edits. User art takes
// precedence even if a replacement has the original width and height.
export function isOriginal(art, signature, width=64, height=64) {
  if (!art.custom) return true;
  if (art.img.width !== width || art.img.height !== height) return false;
  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  const ctx = canvas.getContext('2d');
  ctx.drawImage(art.img, 0, 0);
  let value = 2166136261;
  for (const byte of ctx.getImageData(0,0,width,height).data) {
    value = Math.imul(value ^ byte, 16777619);
  }
  return (value >>> 0) === signature;
}
