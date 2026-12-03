// V1 follow-up: only the array step from V1 (sync helper, no Promise.all, no await).
var cp = require('child_process');
function normalize(name) { return name; }
module.exports = async function listDir(dir) {
  var parts = [normalize(dir)];
  cp.exec('ls ' + parts[0]);
};
