// N2s (A3 new, safe twin of N2): the .then callback discards the tainted value and returns a constant
var cp = require('child_process');
module.exports = async function listDir(dir) {
  var target = await Promise.resolve(dir).then(function (x) { return '/tmp'; });
  cp.exec('ls ' + target);
};
