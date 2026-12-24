// Run from the project root with Node.js. The selected SVG is the source.
const fs = require('fs');
const path = require('path');
const zlib = require('zlib');
const root = path.resolve(__dirname, '..');
const asset = path.join(root, 'assets/slime');
const svg = fs.readFileSync(path.join(asset, 'glacier_bit.svg'), 'utf8');
const pixels = [...svg.matchAll(/<rect x="(\d+)" y="(\d+)" width="1" height="1" fill="(#[0-9a-f]+)"\/>/gi)]
  .map(m => ({x:+m[1], y:+m[2], rgb:[1,3,5].map(i=>parseInt(m[3].slice(i,i+2),16)), hex:m[3]}));
if (!pixels.length) throw Error('No pixel artwork found');
const crcTable = Array.from({length:256}, (_,n)=>{
  let c=n; for(let k=0;k<8;k++) c=c&1?0xedb88320^(c>>>1):c>>>1; return c>>>0;
});
function chunk(type, data) {
  const name=Buffer.from(type), block=Buffer.concat([name,data]);
  let crc=0xffffffff;
  for(const b of block) crc=crcTable[(crc^b)&255]^(crc>>>8);
  const out=Buffer.alloc(data.length+12);
  out.writeUInt32BE(data.length); name.copy(out,4); data.copy(out,8);
  out.writeUInt32BE((crc^0xffffffff)>>>0,data.length+8); return out;
}
function png(size, mode='icon') {
  const channels=mode==='icon'?3:4;
  const data=Buffer.alloc((size*channels+1)*size);
  const start=[33,29,53], end=[13,18,32];
  for(let y=0;y<size;y++) for(let x=0;x<size;x++) {
    const p=y*(size*channels+1)+1+x*channels;
    if(mode==='icon') {
      const t=(x+y)/(2*Math.max(1,size-1));
      for(let k=0;k<3;k++) data[p+k]=Math.round(start[k]*(1-t)+end[k]*t);
    }
  }
  const scale=size/256*(mode==='foreground'||mode==='mono'?0.74:1);
  const offset=(size-256*scale)/2;
  for(const pixel of pixels) {
    if(mode==='mono' && pixel.hex.toLowerCase()==='#263551') continue;
    const x0=Math.round(offset+(16+7*pixel.x)*scale), x1=Math.round(offset+(23+7*pixel.x)*scale);
    const y0=Math.round(offset+(16+7*pixel.y)*scale), y1=Math.round(offset+(23+7*pixel.y)*scale);
    const rgb=mode==='mono'?[255,255,255]:pixel.rgb;
    for(let y=y0;y<y1;y++) for(let x=x0;x<x1;x++) {
      if(x<0||x>=size||y<0||y>=size) continue;
      const p=y*(size*channels+1)+1+x*channels;
      for(let k=0;k<3;k++) data[p+k]=rgb[k];
      if(channels===4) data[p+3]=255;
    }
  }
  const ihdr=Buffer.alloc(13); ihdr.writeUInt32BE(size,0); ihdr.writeUInt32BE(size,4);
  ihdr[8]=8; ihdr[9]=channels===3?2:6;
  return Buffer.concat([Buffer.from([137,80,78,71,13,10,26,10]),chunk('IHDR',ihdr),
    chunk('IDAT',zlib.deflateSync(data)),chunk('IEND',Buffer.alloc(0))]);
}
function save(file, data) { fs.mkdirSync(path.dirname(file),{recursive:true}); fs.writeFileSync(file,data); }
// Keep the API 24 vector resource consistent with the density-specific artwork.
const colors = [...new Set(pixels.map(pixel => pixel.hex))];
const paths = colors.map(color => {
  const data = pixels.filter(pixel => pixel.hex === color)
    .map(pixel => `M${pixel.x},${pixel.y}h1v1h-1z`).join('');
  return `<path android:fillColor="${color}" android:pathData="${data}"/>`;
}).join('');
const vector = `<vector xmlns:android="http://schemas.android.com/apk/res/android" android:width="108dp" android:height="108dp" android:viewportWidth="256" android:viewportHeight="256"><group android:pivotX="128" android:pivotY="128" android:scaleX="0.74" android:scaleY="0.74"><group android:translateX="16" android:translateY="16" android:scaleX="7" android:scaleY="7">${paths}</group></group></vector>`;
save(path.join(root,'android/app/src/main/res/drawable-v24/ic_launcher_foreground.xml'),vector);
for(const [file,mode] of [['glacier_bit_icon.png','icon'],['glacier_bit_foreground.png','foreground'],
  ['glacier_bit_monochrome.png','mono'],['glacier_bit_transparent.png','transparent']]) {
  save(path.join(asset,file),png(1024,mode));
}
// Desktop icons use the same artwork at their native sizes.
const linux=path.join(root,'assets/icon/linux');
for(const dir of fs.readdirSync(linux)) {
  const match=dir.match(/^(\d+)x\d+$/);
  if(match) save(path.join(linux,dir,'apps/finamp.png'),png(+match[1],'icon'));
}
function ico() {
  const sizes=[16,32,48,64,128,256], images=sizes.map(s=>png(s,'icon'));
  const header=Buffer.alloc(6+16*sizes.length); header.writeUInt16LE(1,2); header.writeUInt16LE(sizes.length,4);
  let offset=header.length;
  sizes.forEach((s,i)=>{const p=6+i*16; header[p]=s===256?0:s; header[p+1]=s===256?0:s;
    header.writeUInt16LE(1,p+4); header.writeUInt16LE(32,p+6);
    header.writeUInt32LE(images[i].length,p+8); header.writeUInt32LE(offset,p+12); offset+=images[i].length;});
  return Buffer.concat([header,...images]);
}
save(path.join(root,'windows/runner/resources/app_icon.ico'),ico());
save(path.join(root,'assets/tray/tray_icon.ico'),ico());
save(path.join(root,'assets/tray/tray_icon.png'),png(256,'transparent'));
