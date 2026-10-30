// Generates valid PNG images with zero external dependencies using Node.js zlib
import fs from 'fs';
import zlib from 'zlib';

function createPng(width, height, drawPixel) {
  // RGBA buffer with 1 filter byte per row
  const rowBytes = 1 + width * 4;
  const rawData = Buffer.alloc(rowBytes * height);

  for (let y = 0; y < height; y++) {
    const rowOffset = y * rowBytes;
    rawData[rowOffset] = 0; // Filter type: None

    for (let x = 0; x < width; x++) {
      const [r, g, b, a] = drawPixel(x, y, width, height);
      const pxOffset = rowOffset + 1 + x * 4;
      rawData[pxOffset] = r;
      rawData[pxOffset + 1] = g;
      rawData[pxOffset + 2] = b;
      rawData[pxOffset + 3] = a;
    }
  }

  const compressedData = zlib.deflateSync(rawData);

  // PNG Header
  const signature = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);

  // IHDR Chunk
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(width, 0);
  ihdr.writeUInt32BE(height, 4);
  ihdr[8] = 8; // Bit depth: 8
  ihdr[9] = 6; // Color type: RGBA (6)
  ihdr[10] = 0; // Compression method: deflate
  ihdr[11] = 0; // Filter method: 0
  ihdr[12] = 0; // Interlace: none
  const ihdrChunk = createChunk('IHDR', ihdr);

  // IDAT Chunk
  const idatChunk = createChunk('IDAT', compressedData);

  // IEND Chunk
  const iendChunk = createChunk('IEND', Buffer.alloc(0));

  return Buffer.concat([signature, ihdrChunk, idatChunk, iendChunk]);
}

function createChunk(type, data) {
  const length = data.length;
  const buffer = Buffer.alloc(8 + length + 4);
  buffer.writeUInt32BE(length, 0);
  buffer.write(type, 4, 4, 'ascii');
  data.copy(buffer, 8);

  const crc = crc32(buffer.subarray(4, 8 + length));
  buffer.writeUInt32BE(crc, 8 + length);
  return buffer;
}

// Standard CRC32 table
let crcTable = null;
function makeCrcTable() {
  const table = new Uint32Array(256);
  for (let n = 0; n < 256; n++) {
    let c = n;
    for (let k = 0; k < 8; k++) {
      if (c & 1) c = 0xedb88320 ^ (c >>> 1);
      else c = c >>> 1;
    }
    table[n] = c;
  }
  return table;
}

function crc32(buf) {
  if (!crcTable) crcTable = makeCrcTable();
  let crc = 0xffffffff;
  for (let i = 0; i < buf.length; i++) {
    crc = crcTable[(crc ^ buf[i]) & 0xff] ^ (crc >>> 8);
  }
  return (crc ^ 0xffffffff) >>> 0;
}

// Brand Icon Drawer: Dark luxury slate background, turquoise rounded shield, golden glowing star
function drawAppIcon(x, y, w, h, isMaskable = false) {
  const nx = (x / w) * 2 - 1; // -1 to 1
  const ny = (y / h) * 2 - 1; // -1 to 1
  const dist = Math.sqrt(nx * nx + ny * ny);

  // Corner radius factor
  const r = 0.85;
  const inSquircle = Math.pow(Math.abs(nx), 3.5) + Math.pow(Math.abs(ny), 3.5) < Math.pow(r, 3.5);

  if (!isMaskable && !inSquircle) {
    return [0, 0, 0, 0]; // Transparent outside
  }

  // Base background: Deep gradient #070a12 to #0b0f19
  let bgR = 7 + (ny + 1) * 3;
  let bgG = 10 + (ny + 1) * 4;
  let bgB = 18 + (ny + 1) * 6;

  // Center glow (#00e5b0)
  const centerDist = Math.sqrt(nx * nx + (ny + 0.1) * (ny + 0.1));
  if (centerDist < 0.65) {
    const glow = Math.cos((centerDist / 0.65) * (Math.PI / 2));
    bgR += 0 * glow;
    bgG += 60 * glow;
    bgB += 45 * glow;
  }

  // Shield motif: y in [-0.5, 0.4], x in [-0.45, 0.45]
  const sy = ny + 0.05;
  const sx = nx;
  const shieldWidth = 0.45 * (sy < 0 ? 1 : 1 - Math.pow(sy / 0.45, 2));

  if (Math.abs(sx) < shieldWidth && sy > -0.45 && sy < 0.45) {
    // Inside shield
    const borderDist = Math.min(
      shieldWidth - Math.abs(sx),
      sy - (-0.45),
      0.45 - sy
    );

    if (borderDist < 0.04) {
      // Shield turquoise border #00e5b0
      return [0, 229, 176, 255];
    }

    // Shield inner body #0f172a
    let sR = 15;
    let sG = 23;
    let sB = 42;

    // Golden star at center-top
    const starDist = Math.sqrt(sx * sx + (sy + 0.2) * (sy + 0.2));
    if (starDist < 0.12) {
      return [0, 229, 176, 255];
    }

    return [Math.min(255, sR), Math.min(255, sG), Math.min(255, sB), 255];
  }

  // Squircle border
  if (!isMaskable) {
    const squircleEdge = Math.pow(Math.abs(nx), 3.5) + Math.pow(Math.abs(ny), 3.5);
    if (squircleEdge > Math.pow(r - 0.04, 3.5)) {
      return [0, 229, 176, 180];
    }
  }

  return [Math.min(255, Math.floor(bgR)), Math.min(255, Math.floor(bgG)), Math.min(255, Math.floor(bgB)), 255];
}

fs.writeFileSync('public/pwa-192x192.png', createPng(192, 192, (x, y, w, h) => drawAppIcon(x, y, w, h, false)));
fs.writeFileSync('public/pwa-512x512.png', createPng(512, 512, (x, y, w, h) => drawAppIcon(x, y, w, h, false)));
fs.writeFileSync('public/apple-touch-icon.png', createPng(180, 180, (x, y, w, h) => drawAppIcon(x, y, w, h, false)));
fs.writeFileSync('public/pwa-maskable-512x512.png', createPng(512, 512, (x, y, w, h) => drawAppIcon(x, y, w, h, true)));

console.log('Successfully generated all PWA icons!');
