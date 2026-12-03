// N2 (A3 new, expected limitation): awaited operand is a .then() result, which is still pending at the await site
var cp = require('child_process');
module.exports = async function listDir(dir) {
  var target = await Promise.resolve(dir).then(function (x) { return x; });
  cp.exec('ls ' + target);
};
