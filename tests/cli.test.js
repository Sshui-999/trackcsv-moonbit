const fs = require("node:fs");
const { spawnSync } = require("node:child_process");
const { homedir } = require("node:os");
const path = require("node:path");
const cases = JSON.parse(fs.readFileSync("tests/cases.json", "utf8"));
let failures = 0;
for (const [index, item] of cases.entries()) {
    const result = spawnSync(process.env.MOON || path.join(homedir(), ".moon/bin/moon"), ["run", "--target", "js", "cmd/main"], { input: item.csv, encoding: "utf8" });
    const expected = item.expected.length ? item.expected.join("\n") + "\n" : "OK\n";
    const status = item.expected.length ? 1 : 0;
    if (result.status !== status || result.stdout !== expected) {
        failures++;
        console.error(`case ${index + 1}`, { status: result.status, expectedStatus: status, actual: result.stdout, expected, stderr: result.stderr });
    }
}
console.log(`${cases.length - failures}/${cases.length} MoonBit CLI cases passed`);
process.exitCode = failures ? 1 : 0;