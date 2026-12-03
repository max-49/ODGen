// P1 primary failed case: tainted arg flows through `await` of an async helper into child_process.exec
var cp = require('child_process');
async function normalize(name) { return name; }
module.exports = async function listDir(dir) {
  var target = await normalize(dir);
  cp.exec('ls ' + target);
};
