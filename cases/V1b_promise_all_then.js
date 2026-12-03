// V1 follow-up: Promise.all with .then and NO await. Separates "Promise.all is unmodeled" from "await".
var cp = require('child_process');
async function normalize(name) { return name; }
module.exports = function listDir(dir) {
  return Promise.all([normalize(dir)]).then(function (parts) { cp.exec('ls ' + parts[0]); });
};
