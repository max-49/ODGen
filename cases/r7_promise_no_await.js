var cp = require('child_process');
async function normalize(name) { return name; }
module.exports = async function listDir(dir) {
  var target = normalize(dir);
  cp.exec('ls ' + target);
};
