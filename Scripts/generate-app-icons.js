#!/usr/bin/env node
// Recolor the handwritten Icon Composer project without redrawing or repositioning its SVG,
// and refresh the preview of the primary icon (drawn by render-logo.py).
const fs = require('fs');
const os = require('os');
const path = require('path');
const exec = require('child_process').execFileSync;

const gush = path.join(__dirname, '..', 'Gush');
const source = path.join(__dirname, 'Wordmark.icon');
const output = path.join(gush, 'GeneratedAppIcons');
const colors = {
    Coral: ['461911', 'FF896D'],
    Amber: ['3D2907', 'FFDA69'],
    Sky: ['102B46', '81D6FF'],
    Lilac: ['2F2148', 'CDB3FF'],
    Pink: ['451834', 'FF9BD5'],
};
const sourceJSON = fs.readFileSync(path.join(source, 'icon.json'), 'utf8');
const iconsOnly = process.argv.indexOf('--icons-only') !== -1;
if (process.platform !== 'darwin' && !iconsOnly) {
    throw new Error('Run on a Mac with Xcode to generate both the icon bundles and their preview images.');
}

function solid(hex) {
    const channels = hex.match(/../g).map(function (pair) {
        return (parseInt(pair, 16) / 255).toFixed(5);
    });
    return 'srgb:' + channels.concat('1.00000').join(',');
}

function mkdir(directory) {
    if (!fs.existsSync(directory)) fs.mkdirSync(directory);
}

function renderPreview(directory, iconName, paletteName) {
    if (iconsOnly) return;
    const temp = fs.mkdtempSync(path.join(os.tmpdir(), 'gush-icon-preview-'));
    try {
        exec('xcrun', ['actool', '--compile', temp, '--platform', 'iphonesimulator',
            '--minimum-deployment-target', '26.0', '--target-device', 'iphone', '--target-device', 'ipad',
            '--app-icon', iconName, '--output-partial-info-plist', path.join(temp, 'Info.plist'), directory]);
        const imageset = path.join(gush, 'Assets.xcassets', 'IconPreview' + paletteName + '.imageset');
        mkdir(imageset);
        fs.copyFileSync(path.join(temp, iconName + '76x76@2x~ipad.png'), path.join(imageset, 'Icon.png'));
        fs.writeFileSync(path.join(imageset, 'Contents.json'), JSON.stringify({
            images: [{ filename: 'Icon.png', idiom: 'universal' }],
            info: { author: 'xcode', version: 1 },
        }, null, 2) + '\n');
    } finally {
        fs.rmSync(temp, { recursive: true, force: true });
    }
}

mkdir(output);
renderPreview(path.join(gush, 'AppIcon.icon'), 'AppIcon', 'Jelly');
Object.keys(colors).forEach(function (name) {
    const icon = JSON.parse(sourceJSON);
    const layers = [].concat.apply([], icon.groups.map(function (group) { return group.layers; }));
    const glyph = layers.find(function (layer) { return layer['image-name'] === 'gush.svg'; });
    if (!glyph) throw new Error('Wordmark.icon no longer contains the gush.svg layer');
    icon.fill = { solid: solid(colors[name][0]) };
    glyph.fill = { solid: solid(colors[name][1]) };

    const directory = path.join(output, 'AppIcon' + name + '.icon');
    const assets = path.join(directory, 'Assets');
    mkdir(directory);
    mkdir(assets);
    layers.forEach(function (layer) {
        const file = layer['image-name'];
        if (file) fs.writeFileSync(path.join(assets, file), fs.readFileSync(path.join(source, 'Assets', file)));
    });
    fs.writeFileSync(path.join(directory, 'icon.json'), JSON.stringify(icon, null, 2) + '\n');
    renderPreview(directory, 'AppIcon' + name, name);
});
