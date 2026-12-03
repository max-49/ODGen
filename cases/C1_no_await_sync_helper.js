// C1 matched control: identical to P1 except the helper is sync and the call is not awaited
var cp = require('child_process');
function normalize(name) { return name; }
module.exports = async function listDir(dir) {
  var target = normalize(dir);
  cp.exec('ls ' + target);
};
