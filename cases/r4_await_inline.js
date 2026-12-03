var cp = require('child_process');
async function normalize(name) { return name; }
module.exports = async function listDir(dir) {
  cp.exec('ls ' + (await normalize(dir)));
};
