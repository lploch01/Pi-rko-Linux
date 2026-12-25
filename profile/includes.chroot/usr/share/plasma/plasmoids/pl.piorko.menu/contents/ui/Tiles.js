const widths = [1, 2, 4, 4]
const heights = [1, 2, 2, 4]
const columns = 6

function initial() {
    return ["firefox-esr", "org.kde.dolphin", "org.kde.discover",
            "org.kde.kwrite", "org.kde.kcalc", "org.kde.gwenview",
            "systemsettings", "org.kde.konsole", "org.kde.plasma-systemmonitor"]
        .map((name, i) => ({app: name + ".desktop", size: 1, x: i%3*2, y: Math.floor(i/3)*2}))
}

function restore(raw) {
    try {
        const tiles = JSON.parse(raw)
        if (Array.isArray(tiles) && tiles.every((t,i) => typeof t.app === "string" &&
            Number.isInteger(t.size) && t.size >= 0 && t.size < widths.length &&
            Number.isInteger(t.x) && t.x >= 0 && t.x + widths[t.size] <= columns &&
            Number.isInteger(t.y) && t.y >= 0 && t.y < 10000 &&
            tiles.slice(0,i).every(other => t.app !== other.app && !overlap(t,other)))) return tiles
    } catch (e) {}
    return initial()
}

function overlap(a,b) {
    return a.x < b.x + widths[b.size] && b.x < a.x + widths[a.size] &&
           a.y < b.y + heights[b.size] && b.y < a.y + heights[a.size]
}

function fit(tiles, t) {
    for (let y=0; ; ++y) {
        for (let x=0; x+widths[t.size]<=columns; ++x) {
            const candidate = {app:t.app, size:t.size, x:x, y:y}
            if (!tiles.some(other => overlap(candidate,other))) return candidate
        }
    }
}

function place(tiles, app, size, x, y) {
    const rest = tiles.filter(t => t.app !== app)
    if (size < 0) return rest
    const old = tiles.find(t => t.app === app)
    if (!old) return rest.concat([fit(rest, {app:app, size:size})])
    const moved = {app:app, size:size, x:Math.max(0, Math.min(columns-widths[size], x ?? old.x)),
                   y:Math.max(0, y ?? old.y)}
    const result = rest.filter(t => !overlap(t,moved))
    result.push(moved)
    for (const t of rest.filter(t => overlap(t,moved))) {
        const swap = {app:t.app, size:t.size, x:old.x, y:old.y}
        result.push(swap.x + widths[t.size] <= columns && !result.some(o => overlap(o, swap))
                    ? swap : fit(result, t))
    }
    return result
}
