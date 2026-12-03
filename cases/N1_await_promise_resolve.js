// N1 (A3 new, variant): awaited operand is a Promise built by the modeled Promise.resolve
var cp = require('child_process');
module.exports = async function listDir(dir) {
  var target = await Promise.resolve(dir);
  cp.exec('ls ' + target);
};
