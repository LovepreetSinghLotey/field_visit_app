// Run from the project root with Node and sharp available.
const fs = require('node:fs');
const sharp = require('sharp');
const svg = fs.readFileSync('assets/brand/field-log.svg', 'utf8');
const ios = 'ios/Runner/Assets.xcassets';
const res = 'android/app/src/main/res';
async function render(file, size, scale = 1, transparent = false) {
  const rect = svg.match(/<rect[^>]+\/>/)[0];
  const inset = 50 * (1 - scale);
  const source = svg.replace(rect, (transparent ? '' : rect) +
    `<g transform="translate(${inset} ${inset}) scale(${scale})">`).replace('</svg>', '</g></svg>');
  const image = sharp(Buffer.from(source)).resize(size);
  if (!transparent) image.removeAlpha();
  await image.png().toFile(file);
}
async function build() {
  const icons = ios + '/AppIcon.appiconset';
  for (const item of JSON.parse(fs.readFileSync(icons + '/Contents.json')).images) {
    await render(icons + '/' + item.filename, parseFloat(item.size) * parseFloat(item.scale));
  }
  for (const scale of [1, 2, 3]) {
    const suffix = scale === 1 ? '' : '@' + scale + 'x';
    await render(ios + '/FieldMark.imageset/LaunchImage' + suffix + '.png', 150 * scale, 1, true);
  }
  for (const [density, factor] of Object.entries({mdpi:1, hdpi:1.5, xhdpi:2, xxhdpi:3, xxxhdpi:4})) {
    const dir = res + '/drawable-' + density;
    fs.mkdirSync(dir, {recursive:true});
    await render(res + '/mipmap-' + density + '/ic_launcher.png', 48 * factor);
    await render(dir + '/field_foreground.png', 108 * factor, .72, true);
    await render(dir + '/field_splash.png', 288 * factor, .52, true);
  }
}
build();
