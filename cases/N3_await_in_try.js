// N3 (A3 new, variant; from A2 candidates/V_await_in_try.js): P1 inside try/catch
var cp = require('child_process');
async function normalize(name) { return name; }
module.exports = async function listDir(dir) {
  try { var target = await normalize(dir); cp.exec('ls ' + target); } catch (e) {}
};
