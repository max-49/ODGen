async function getKey(k) { return k; }
module.exports = async function setPath(obj, k1, k2, v) {
  var a = await getKey(k1);
  obj[a][k2] = v;
};
