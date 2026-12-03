// N4 (A3 new, variant): taint crosses two awaits (one inside a nested async helper)
var cp = require('child_process');
async function inner(name) { return name; }
async function outer(name) { var v = await inner(name); return v; }
module.exports = async function listDir(dir) {
  var target = await outer(dir);
  cp.exec('ls ' + target);
};
