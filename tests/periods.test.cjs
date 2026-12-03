const assert = require("node:assert/strict");
const { readFileSync } = require("node:fs");
const { join } = require("node:path");
const { test } = require("node:test");
const { runInNewContext } = require("node:vm");

// Load the same JavaScript that QML imports.
const source = readFileSync(join(__dirname, "../Periods.js"), "utf8");
const { key, move } = runInNewContext(source + "\n;({ key, move })");

test("daily arrows cross weekdays, leap days, and years", () => {
    const leapEve = new Date(2028, 1, 28);
    assert.equal(key(move(leapEve, 0, 1), 0), "daily:2028-02-29");
    assert.equal(key(move(leapEve, 0, 7), 0), "daily:2028-03-06");
    assert.equal(key(move(new Date(2027, 0, 1), 0, -1), 0), "daily:2026-12-31");
});

test("weeks start on Monday, including across a year boundary", () => {
    const friday = new Date(2027, 0, 1);
    assert.equal(key(friday, 1), "weekly:2026-12-28");
    assert.equal(key(new Date(2027, 0, 3), 1), "weekly:2026-12-28");
    assert.equal(key(move(friday, 1, 1), 1), "weekly:2027-01-04");
});

test("month navigation anchors before moving from a long month", () => {
    const january = new Date(2027, 0, 31);
    assert.equal(key(move(january, 2, 1), 2), "monthly:2027-02-01");
    assert.equal(key(move(january, 2, -1), 2), "monthly:2026-12-01");
    assert.equal(key(january, 2), "monthly:2027-01-01");
});
