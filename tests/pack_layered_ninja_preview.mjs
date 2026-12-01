import { copyFileSync, mkdirSync, readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { crc32 } from 'node:zlib';

const [framesRoot, output, mode] = process.argv.slice(2);
if (!framesRoot || !output) {
  throw new Error('Pass the PNG sequence directory and the destination directory.');
}

const signature = Buffer.from([137, 80, 78, 71, 13, 10, 26, 10]);

function readFrame(path) {
  const png = readFileSync(path);
  if (!png.subarray(0, 8).equals(signature)) {
    throw new Error(`Invalid PNG signature: ${path}`);
  }
  const header = png.subarray(16, 29);
  if (header[8] !== 8 || header[9] !== 6) {
    throw new Error(`Expected 8-bit RGBA: ${path}`);
  }
  const blocks = [];
  for (let offset = 8; offset < png.length;) {
    const size = png.readUInt32BE(offset);
    const kind = png.toString('ascii', offset + 4, offset + 8);
    if (kind === 'IDAT') {
      blocks.push(png.subarray(offset + 8, offset + 8 + size));
    }
    offset += size + 12;
  }
  if (blocks.length === 0) {
    throw new Error(`No image data: ${path}`);
  }
  return { header, data: Buffer.concat(blocks) };
}

function chunk(kind, payload) {
  const bytes = Buffer.alloc(payload.length + 12);
  bytes.writeUInt32BE(payload.length);
  bytes.write(kind, 4, 4, 'ascii');
  payload.copy(bytes, 8);
  bytes.writeUInt32BE(crc32(bytes.subarray(4, -4)), bytes.length - 4);
  return bytes;
}

function animation(frames, fps) {
  const header = frames[0].header;
  const control = Buffer.alloc(8);
  control.writeUInt32BE(frames.length);
  const chunks = [signature, chunk('IHDR', header), chunk('acTL', control)];
  let sequence = 0;
  for (const [index, frame] of frames.entries()) {
    if (!frame.header.equals(header)) {
      throw new Error(`Frame ${index} dimensions or format differ from the first frame.`);
    }
    const frameControl = Buffer.alloc(26);
    frameControl.writeUInt32BE(sequence++, 0);
    header.copy(frameControl, 4, 0, 8);
    frameControl.writeUInt16BE(1, 20);
    frameControl.writeUInt16BE(fps, 22);
    chunks.push(chunk('fcTL', frameControl));
    if (index === 0) {
      chunks.push(chunk('IDAT', frame.data));
    } else {
      const frameData = Buffer.alloc(frame.data.length + 4);
      frameData.writeUInt32BE(sequence++);
      frame.data.copy(frameData, 4);
      chunks.push(chunk('fdAT', frameData));
    }
  }
  chunks.push(chunk('IEND', Buffer.alloc(0)));
  return Buffer.concat(chunks);
}

const clips = mode === '--ground-run' ? [
  ['run', 'so-sanh-chay.png', 24, 30],
] : mode === '--forest-polish' ? [
  ['polish', 'dung-chay-va-leo.png', 46, 15],
] : mode === '--forest-motion' ? [
  ['idle', 'dung-yen.png', 30, 12],
  ['run', 'chay.png', 24, 30],
] : [
  ['idle', 'dung-yen.png', 30, 12],
  ['run', 'chay.png', 14, 24],
  ['slash', 'chem.png', 20, 22],
];

mkdirSync(output, { recursive: true });
for (const [motion, name, count, fps] of clips) {
  const directory = join(framesRoot, motion);
  const files = readdirSync(directory).filter((name) => /^\d{3}\.png$/.test(name)).sort();
  if (files.length !== count) {
    throw new Error(`Expected ${count} frames for ${motion}, found ${files.length}.`);
  }
  const frames = files.map((file) => readFrame(join(directory, file)));
  writeFileSync(join(output, name), animation(frames, fps));
}
if (mode === '--forest-motion' || mode === '--ground-run') {
  copyFileSync(join(framesRoot, 'trong-game.png'), join(output, 'trong-game.png'));
} else if (mode !== '--forest-polish') {
  copyFileSync(join(framesRoot, 'idle', '000.png'), join(output, 'can-canh.png'));
}
