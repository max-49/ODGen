// SP1 (A3 new, regression for the AST_YIELD flag gate): spread (also parsed as AST_YIELD), no await
var cp = require('child_process');
module.exports = async function listDir(dir) {
  var args = ['ls ' + dir];
  cp.exec(...args);
};
