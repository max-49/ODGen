// S1 (A3 new, safe control for false edges): tainted value is awaited but only a constant reaches the sink
var cp = require('child_process');
async function normalize(name) { return name; }
module.exports = async function listDir(dir) {
  var t = await normalize(dir);
  var c = await normalize('/tmp');
  cp.exec('ls ' + c);
};
