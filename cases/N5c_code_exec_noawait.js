// N5c (A3 new, matched control for N5): same, sync helper and no await
function normalize(s) { return s; }
module.exports = async function run(expr) {
  var code = normalize(expr);
  return eval(code);
};
