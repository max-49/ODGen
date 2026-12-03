// N5 (A3 new, variant on another checker): eval sink, code string passes through await
async function normalize(s) { return s; }
module.exports = async function run(expr) {
  var code = await normalize(expr);
  return eval(code);
};
