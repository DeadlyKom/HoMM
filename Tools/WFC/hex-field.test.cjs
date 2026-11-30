const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');
const vm = require('node:vm');

const html = fs.readFileSync(path.join(__dirname, 'hex-field.html'), 'utf8');
const script = html.match(/<script>([\s\S]*?)<\/script>/)[1];

class Polygon {
    points = [];

    moveTo(x, y) { this.points.push([x, y]); }
    lineTo(x, y) { this.points.push([x, y]); }
    closePath() {}
}

class Element {
    handlers = {};
    dataset = {};
    images = new Map();

    get rgba() { return this.pixels ??= new Uint8ClampedArray(this.width * this.height * 4); }
    getContext() { return this; }
    getBoundingClientRect() { return { left: 0, top: 0, width: this.width, height: this.height }; }
    setAttribute() {}
    setPointerCapture() {}
    append() {}
    addEventListener(event, handler) { this.handlers[event] = handler; }
    stroke() {}
    fill() {}
    clearRect() { this.images.clear(); }
    drawImage(image, x, y) { this.images.set(`${x},${y}`, image); }
    getImageData() { return { data: this.rgba.slice() }; }
    putImageData(image) { this.pixels = image.data; }

    fillRect(x, y) {
        const color = Number.parseInt(this.fillStyle.slice(1), 16);
        this.rgba.set([color >> 16, (color >> 8) & 255, color & 255, 255], (y * this.width + x) * 4);
    }

    isPointInPath(polygon, x, y) {
        let inside = false;
        for (let current = 0, previous = polygon.points.length - 1; current < polygon.points.length; previous = current++) {
            const [ax, ay] = polygon.points[current];
            const [bx, by] = polygon.points[previous];
            if ((ay > y) !== (by > y) && x < ax + (bx - ax) * (y - ay) / (by - ay)) inside = !inside;
        }
        return inside;
    }
}

function createPrototype(randomRolls) {
    const elements = new Map();
    const downloads = [];
    let savedBlob;
    const document = {
        body: { append() {} },
        querySelector(id) {
            if (!elements.has(id)) elements.set(id, new Element());
            return elements.get(id);
        },
        createElement(tag) {
            if (tag !== 'a') return new Element();
            return {
                click() { downloads.push({ filename: this.download, blob: savedBlob }); },
                remove() {}
            };
        }
    };
    const url = {
        createObjectURL(blob) { savedBlob = blob; return 'blob:wfc-test'; },
        revokeObjectURL() {}
    };
    let seed = 71;
    let rollIndex = 0;
    const math = Object.create(Math);
    math.random = () => {
        if (randomRolls) {
            assert.ok(rollIndex < randomRolls.length);
            return randomRolls[rollIndex++];
        }
        seed = (Math.imul(1664525, seed) + 1013904223) >>> 0;
        return seed / 2 ** 32;
    };
    const context = vm.createContext({ document, Path2D: Polygon, atob, Math: math, Blob, URL: url,
        setTimeout: fn => fn() });
    vm.runInContext(script, context, { filename: 'hex-field.html' });
    const { board, cells, rows, tiles, tileButtons, neighbors, compatibleContacts } = vm.runInContext(
        '({ board, cells, rows, tiles, tileButtons, neighbors, compatibleContacts })', context);

    function selectTile(id) {
        const { button } = tileButtons.find(tile => tile.id === id);
        button.handlers.click();
    }

    function paint(id, cell) {
        selectTile(id);
        const point = { pointerId: 1, button: 0, clientX: cell.x + 12, clientY: cell.y + 11 };
        board.handlers.pointerdown({ ...point, buttons: 1 });
        board.handlers.pointerup({ ...point, buttons: 0 });
    }

    function click(id) {
        elements.get(id).handlers.click();
    }

    function generate() {
        click('#generate');
        assert.match(elements.get('#generation-status').textContent, /Поле сгенерировано/);
    }

    async function downloadLog() {
        click('#download-log');
        const { filename, blob } = downloads.at(-1);
        assert.equal(filename, 'hex-field-debug.json');
        assert.equal(blob.type, 'application/json');
        return JSON.parse(await blob.text());
    }

    return { board, cells, rows, tiles, neighbors, compatibleContacts, selectTile, paint, click, generate, downloadLog };
}

test('Все четыре варианта нарисованной травы сохраняют рисунок рядом с водой', () => {
    for (const id of ['meadow', 'meadow-1', 'meadow-2', 'meadow-3']) {
        const { board, cells, rows, tiles, paint, generate } = createPrototype();
        const cell = cells[rows[4][4]];
        for (const other of cells) paint(other === cell ? id : 'water', other);
        for (let run = 0; run < 6; run++) {
            generate();
            assert.equal(cell.fixedTile, id);
            assert.equal(cell.tile, id);
            const image = board.images.get(`${cell.x},${cell.y}`);
            assert.equal(image, tiles.get(id).sprite);
            assert.ok(image.rgba.every((channel, index) => index % 4 !== 2 || channel === 0));
        }
    }
});

test('Трава поверх воды стирает ручную водную отметку', () => {
    const { cells, rows, tiles, paint, generate } = createPrototype();
    const cell = cells[rows[4][4]];
    paint('water', cell);
    generate();
    assert.equal(cell.tile, 'water');

    paint('meadow-1', cell);
    generate();
    assert.equal(cell.fixedTile, 'meadow-1');
    assert.equal(cell.tile, 'meadow-1');
    assert.ok(cells.every(candidate => tiles.get(candidate.tile).waterMask === 0));
});

test('Перекраска визуально сухой клетки стирает оставшуюся под ней отметку воды', () => {
    const { cells, rows, tiles, neighbors, paint, generate } = createPrototype();
    const index = rows[4][4];
    const cell = cells[index];
    paint('water', cell);
    for (const neighbor of neighbors[index]) paint('meadow', cells[neighbor]);
    generate();
    assert.equal(cell.fixedTile, 'water');
    assert.equal(tiles.get(cell.tile).waterMask, 0);

    paint(cell.tile, cell);
    assert.equal(cell.fixedTile, cell.tile);
    assert.notEqual(cell.fixedTile, 'water');
    generate();
    assert.ok(cells.every(candidate => tiles.get(candidate.tile).waterMask === 0));
});

test('Отдельные пары берегов осушаются, остальной водоём и нарисованная трава сохраняются', () => {
    const { cells, rows, neighbors, tiles, paint, generate } = createPrototype();
    const upper = rows[1][4];
    const lower = rows[4][4];
    const upperNeighbor = neighbors[upper][1];
    const lowerNeighbor = neighbors[lower][0];
    const deepWater = rows[6][2];
    const smallPatches = [upper, upperNeighbor, lower, lowerNeighbor];
    const open = new Set([...smallPatches, deepWater, ...neighbors[deepWater]]);
    for (const [index, cell] of cells.entries()) {
        if (!open.has(index)) paint('meadow', cell);
    }
    for (const index of [upper, upperNeighbor, lower, deepWater]) paint('water', cells[index]);

    for (let run = 0; run < 12; run++) {
        generate();
        assert.ok(smallPatches.every(index => tiles.get(cells[index].tile).waterMask === 0));
        assert.equal(cells[deepWater].tile, 'water');
        assert.ok(cells.filter(cell => cell.fixedTile === 'meadow').every(cell => cell.tile === 'meadow'));
    }
});

test('Треугольник из трёх отмеченных водных клеток сохраняется без сплошной воды', () => {
    const { cells, rows, tiles, paint, generate } = createPrototype();
    const triangle = new Set([rows[3][4], rows[3][5], rows[4][5]]);
    for (const [index, cell] of cells.entries()) {
        paint(triangle.has(index) ? 'water' : 'meadow', cell);
    }

    for (let run = 0; run < 12; run++) {
        generate();
        for (const [index, cell] of cells.entries()) {
            if (triangle.has(index)) {
                assert.match(cell.tile, /^coast-2-/);
                assert.equal(tiles.get(cell.tile).wetCount, 2);
            } else {
                assert.equal(cell.tile, 'meadow');
            }
        }
    }
});

test('Объекты появляются на траве, нарисованной вручную', () => {
    const { cells, paint, generate } = createPrototype();
    for (const cell of cells) paint('meadow', cell);

    generate();
    assert.ok(cells.every(cell => cell.fixedTile === 'meadow' && cell.tile === 'meadow'));
    assert.equal(cells.filter(cell => cell.object !== null).length, Math.round(cells.length / 5));
});

test('Журнал сохраняет мазки и позволяет повторить генерацию', async () => {
    const prototype = createPrototype();
    const { cells, rows, paint, click, selectTile, generate, downloadLog } = prototype;
    paint('water', cells[rows[4][4]]);
    paint('meadow', cells[rows[4][5]]);
    click('#edit-exclusions');
    selectTile('meadow-1');
    click('#edit-exclusions');
    generate();
    const log = await downloadLog();
    assert.equal(log.format, 1);
    assert.equal(log.lastGeneration.outcome, 'success');
    assert.deepEqual(log.lastGeneration.pins, [
        { row: 5, col: 5, brush: 'water' },
        { row: 5, col: 6, brush: 'meadow' }
    ]);
    assert.deepEqual(log.lastGeneration.excludedTiles, ['meadow-1']);
    assert.deepEqual(log.events.find(event => event.action === 'paint').changes, [{
        row: 5, col: 5, before: { input: null, tile: 'empty' }, after: { input: 'water', tile: 'water' }
    }]);
    assert.ok(log.lastGeneration.randomRolls.length > 0);

    const replay = createPrototype(log.lastGeneration.randomRolls);
    for (const { row, col, brush } of log.lastGeneration.pins) {
        replay.paint(brush, replay.cells[replay.rows[row - 1][col - 1]]);
    }
    replay.click('#edit-exclusions');
    for (const id of log.lastGeneration.excludedTiles) replay.selectTile(id);
    replay.click('#edit-exclusions');
    replay.generate();
    const repeated = await replay.downloadLog();
    assert.deepEqual(repeated.currentField, log.currentField);
    assert.deepEqual(repeated.lastGeneration.randomRolls, log.lastGeneration.randomRolls);

    click('#clear-field');
    const cleared = await downloadLog();
    assert.equal(cleared.events.at(-1).action, 'clear');
    assert.deepEqual(cleared.lastGeneration, log.lastGeneration);
    assert.ok(cleared.currentField.every(cell => cell.input === null && cell.tile === 'empty'));
});

test('Журнал сохраняет координаты конфликта', async () => {
    const { cells, rows, paint, click, downloadLog } = createPrototype();
    paint('coast-1-0', cells[rows[4][4]]);
    paint('meadow', cells[rows[4][5]]);
    click('#generate');
    const { lastGeneration } = await downloadLog();
    assert.equal(lastGeneration.outcome, 'conflict');
    assert.deepEqual(lastGeneration.conflict, { row: 5, col: 6 });
    assert.match(lastGeneration.message, /Несовместимые стыки/);
});

test('Частичная очистка удаляет генерацию и восстанавливает ручные кисти', async () => {
    const { cells, rows, neighbors, tiles, paint, click, generate, downloadLog } = createPrototype();
    const index = rows[4][4];
    const water = cells[index];
    paint('water', water);
    for (const neighbor of neighbors[index]) paint('meadow', cells[neighbor]);
    generate();
    assert.equal(tiles.get(water.tile).waterMask, 0);
    assert.ok(cells.some(cell => cell.object !== null));
    assert.ok(cells.every(cell => cell.tile !== 'empty'));

    click('#clear-generated');
    assert.equal(water.fixedTile, 'water');
    assert.equal(water.tile, 'water');
    assert.ok(neighbors[index].every(neighbor => cells[neighbor].tile === 'meadow'));
    assert.ok(cells.every(cell => cell.tile === (cell.fixedTile ?? 'empty') && cell.object === null));
    const log = await downloadLog();
    assert.equal(log.events.at(-1).action, 'clear-generated');
    assert.equal(log.lastGeneration.outcome, 'success');

    generate();
    assert.equal(tiles.get(water.tile).waterMask, 0);
});

test('ПКМ стирает клетку и мазок, сохраняя выбранную кисть для ЛКМ', async () => {
    const { board, cells, rows, paint, generate, downloadLog } = createPrototype();
    const row = rows[4].map(index => cells[index]);
    for (const cell of row) paint('meadow', cell);
    generate();
    const objectCell = cells.find(cell => !row.includes(cell) && cell.object !== null);
    assert.ok(objectCell);
    const point = cell => ({ pointerId: 1, clientX: cell.x + 12, clientY: cell.y + 11 });

    board.handlers.pointerdown({ ...point(objectCell), button: 2, buttons: 2 });
    board.handlers.pointerup({ ...point(objectCell), button: 2, buttons: 0 });
    assert.equal(objectCell.tile, 'empty');
    assert.equal(objectCell.object, null);

    board.handlers.pointerdown({ ...point(row[0]), button: 2, buttons: 2 });
    board.handlers.pointermove({ ...point(row.at(-1)), button: -1, buttons: 2 });
    board.handlers.pointerup({ ...point(row.at(-1)), button: 2, buttons: 0 });
    assert.ok(row.every(cell => cell.tile === 'empty' && cell.fixedTile === null));
    const log = await downloadLog();
    assert.equal(log.selectedBrush, 'meadow');
    assert.equal(log.events.at(-1).brush, 'empty');
    assert.equal(log.events.at(-1).changes.length, row.length);

    let menuPrevented = false;
    board.handlers.contextmenu({ preventDefault() { menuPrevented = true; } });
    assert.equal(menuPrevented, true);
    board.handlers.pointerdown({ ...point(row[0]), button: 0, buttons: 1 });
    board.handlers.pointerup({ ...point(row[0]), button: 0, buttons: 0 });
    assert.equal(row[0].fixedTile, 'meadow');
});

const grassPairs = new Set(['1-1', '1-2', '2-1', '2-2', '2-3', '3-2', '3-3']);

test('На каждой из шести граней действует точная таблица стыков травы', () => {
    const { tiles, compatibleContacts } = createPrototype();
    const grass = ['meadow', 'meadow-1', 'meadow-2'].map(id => tiles.get(id));
    assert.deepEqual(grass.map(tile => tile.grassTier), [1, 2, 3]);
    for (const left of grass) {
        for (const right of grass) {
            const pair = `${left.grassTier}-${right.grassTier}`;
            for (let direction = 0; direction < 6; direction++) {
                const opposite = (direction + 3) % 6;
                const joins = compatibleContacts[left.contacts[direction]] & right.contacts[opposite];
                assert.equal(Boolean(joins), grassPairs.has(pair), `${pair}, грань ${direction + 1}`);
            }
        }
    }
});

test('Генерация соблюдает тиры и исправляет прямой стык 1–3 одной заменой', async () => {
    const { cells, rows, tiles, neighbors, paint, click, generate, downloadLog } = createPrototype();
    const water = cells[rows[4][4]];
    paint('water', water);
    for (let run = 0; run < 24; run++) {
        generate();
        for (const [index, cell] of cells.entries()) {
            assert.notEqual(cell.tile, 'meadow-3');
            const tier = tiles.get(cell.tile).grassTier;
            if (tier === null) continue;
            for (const neighbor of neighbors[index]) {
                if (neighbor === undefined) continue;
                const other = tiles.get(cells[neighbor].tile).grassTier;
                if (other !== null) assert.ok(grassPairs.has(`${tier}-${other}`), `пара ${tier}-${other}`);
            }
        }
    }

    click('#clear-field');
    paint('meadow-2', cells[rows[4][0]]);
    paint('meadow', cells[rows[5][0]]);
    generate();
    const log = await downloadLog();
    assert.deepEqual(log.lastGeneration.grassChanges, [{ row: 6, col: 1, from: 'meadow', to: 'meadow-1' }]);
    assert.equal(cells[rows[4][0]].tile, 'meadow-2');
    assert.equal(cells[rows[5][0]].fixedTile, 'meadow');
});

test('Один тайл третьего тира достраивается сухой травой с переходом ко второму тиру', () => {
    const { cells, rows, tiles, neighbors, paint, generate } = createPrototype();
    const center = rows[3][3];
    paint('meadow-2', cells[center]);

    generate();
    assert.equal(cells[center].tile, 'meadow-2');
    assert.ok(cells.every(cell => tiles.get(cell.tile).grassTier !== null));
    assert.ok(neighbors[center].every(index => tiles.get(cells[index].tile).grassTier >= 2));

    const across = rows[3][5];
    paint('meadow', cells[across]);
    generate();
    assert.equal(cells[center].tile, 'meadow-2');
    assert.equal(cells[across].tile, 'meadow');
    assert.equal(cells[rows[3][4]].tile, 'meadow-1');
});

test('Одна смена центрального тира устраняет все шесть конфликтов', async () => {
    const { cells, rows, neighbors, paint, generate, downloadLog } = createPrototype();
    const center = rows[3][3];
    paint('meadow-2', cells[center]);
    for (const neighbor of neighbors[center]) paint('meadow', cells[neighbor]);

    generate();
    const { lastGeneration } = await downloadLog();
    assert.deepEqual(lastGeneration.grassChanges, [{ row: 4, col: 4, from: 'meadow-2', to: 'meadow-1' }]);
    assert.ok(neighbors[center].every(index => cells[index].tile === 'meadow'));
});

test('Конфликт травы устраняется одной заменой и с исключённым вторым тиром', async () => {
    const { cells, rows, paint, click, selectTile, generate, downloadLog } = createPrototype();
    paint('meadow', cells[rows[4][4]]);
    paint('meadow-2', cells[rows[4][5]]);
    click('#edit-exclusions');
    selectTile('meadow-1');
    click('#edit-exclusions');

    generate();
    const { lastGeneration } = await downloadLog();
    assert.equal(lastGeneration.grassChanges.length, 1);
    assert.equal(cells[rows[4][4]].tile, cells[rows[4][5]].tile);
    assert.ok(cells.every(cell => cell.tile === 'meadow' || cell.tile === 'meadow-2'));
});
