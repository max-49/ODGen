var cp = require('child_process');
async function normalize(name) { return name; }
module.exports = async function listDir(dir) {
  var parts = await Promise.all([normalize(dir)]);
  cp.exec('ls ' + parts[0]);
};
