// Independent ground truth by concrete execution (no ODGen involved). Reused from A2; code_exec added in A3.
// Usage: node validate.js <case.js> <os_command|proto_pollution|code_exec> <marker_path>
const [,, file, vt, marker] = process.argv;
const m = require(file);
const f = typeof m === 'function' ? m : Object.values(m).find(v => typeof v === 'function');
(async () => {
  if (vt === 'os_command') {
    await f('. ; echo pwned > ' + marker);          // harmless payload: writes a marker file
    await new Promise(r => setTimeout(r, 1000));     // let the child process finish
    console.log(require('fs').existsSync(marker) ? 'VULNERABLE (injected command ran; marker created)'
                                                  : 'SAFE (no marker; injected command did not run)');
  } else if (vt === 'proto_pollution') {
    await f({}, '__proto__', 'polluted_by_case', 'yes');
    console.log(({}).polluted_by_case === 'yes' ? 'VULNERABLE (Object.prototype polluted)'
                                                : 'SAFE (Object.prototype unchanged)');
  } else if (vt === 'code_exec') {                   // A3: attacker-supplied JS runs inside eval
    await f("globalThis.__a3_pwned = 'yes'");
    console.log(globalThis.__a3_pwned === 'yes' ? 'VULNERABLE (injected code ran)'
                                                : 'SAFE (injected code did not run)');
  } else { console.log('UNSUPPORTED vul_type ' + vt); }
})();
