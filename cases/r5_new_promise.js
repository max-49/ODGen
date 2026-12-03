var cp = require('child_process');
module.exports = async function listDir(dir) {
  var target = await new Promise(function (resolve) { resolve(dir); });
  cp.exec('ls ' + target);
};
