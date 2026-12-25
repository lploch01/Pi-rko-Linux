// Layout rules of the Piórko menu tiles. Run: node tests/tiles.test.js
const fs = require("fs")
const path = require("path")
const assert = require("assert")
const src = fs.readFileSync(path.join(__dirname,
    "../profile/includes.chroot/usr/share/plasma/plasmoids/pl.piorko.menu/contents/ui/Tiles.js"), "utf8")
const T = new Function(src + "\nreturn {widths, heights, columns, initial, restore, overlap, fit, place}")()

function valid(tiles) {
    tiles.forEach((t, i) => {
        assert.ok(t.x >= 0 && t.y >= 0 && t.x + T.widths[t.size] <= T.columns, JSON.stringify(t))
        tiles.slice(0, i).forEach(o => {
            assert.notStrictEqual(o.app, t.app)
            assert.ok(!T.overlap(o, t), JSON.stringify([o, t]))
        })
    })
}

const start = T.initial()
assert.strictEqual(start.length, 9)
valid(start)
assert.deepStrictEqual(T.restore("nie json"), start)
assert.deepStrictEqual(T.restore(JSON.stringify([{app: "a", size: 9, x: 0, y: 0}])), start)
assert.deepStrictEqual(T.restore(JSON.stringify([])), [])
const overlapping = [{app: "a", size: 1, x: 0, y: 0}, {app: "b", size: 1, x: 1, y: 1}]
assert.deepStrictEqual(T.restore(JSON.stringify(overlapping)), start)

let layout = start
for (const [app, size, x, y] of [
        ["firefox-esr.desktop", 3, 2, 0], ["org.kde.kcalc.desktop", 0, 5, 5],
        ["nowa.desktop", 2], ["org.kde.dolphin.desktop", -1], ["firefox-esr.desktop", 1, 0, 0]]) {
    layout = T.place(layout, app, size, x, y)
    valid(layout)
}
assert.ok(!layout.some(t => t.app === "org.kde.dolphin.desktop"))
assert.ok(layout.some(t => t.app === "nowa.desktop"))
assert.strictEqual(layout.length, 9)
assert.deepStrictEqual(T.restore(JSON.stringify(layout)), layout)
console.log("Tiles.js: OK")
