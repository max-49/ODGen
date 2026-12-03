// S2 (A3 new, safe control for false edges): awaited tainted value is overwritten with a constant before the sink
var cp = require('child_process');
async function normalize(name) { return name; }
module.exports = async function listDir(dir) {
  var target = await normalize(dir);
  target = '/tmp';
  cp.exec('ls ' + target);
};
